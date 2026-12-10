// SPDX-License-Identifier: GPL-3.0-or-later

import { Logger } from "@utils/Logger";
import definePlugin, { PluginNative } from "@utils/types";
import { findStore } from "@webpack";
import { ChannelStore, GuildMemberStore, GuildStore, SelectedChannelStore, UserStore } from "@webpack/common";

interface VoiceState {
    userId: string;
    mute: boolean;
    selfMute: boolean;
    deaf: boolean;
    selfDeaf: boolean;
}

interface DiscordVoice {
    voiceStates: { getVoiceStatesForChannel(channelId: string): Record<string, VoiceState>; };
    mediaEngine: {
        isSelfMute(): boolean;
        isSelfDeaf(): boolean;
        addChangeListener(listener: () => void): void;
        removeChangeListener(listener: () => void): void;
    };
}

const Native = VencordNative.pluginHelpers.phosVoice as PluginNative<typeof import("./native")>;
const logger = new Logger("phosVoice");
const speakingUserIds = new Set<string>();

let discord: DiscordVoice | null = null;
let publishQueued = false;
let publishedState = "";

function hasMethods(candidate: unknown, methods: string[]): boolean {
    return candidate != null && methods.every(method => typeof (candidate as Record<string, unknown>)[method] === "function");
}

function resolveDiscord(): DiscordVoice | null {
    try {
        const voiceStates = findStore("VoiceStateStore");
        const mediaEngine = findStore("MediaEngineStore");
        const complete = hasMethods(voiceStates, ["getVoiceStatesForChannel"])
            && hasMethods(mediaEngine, ["isSelfMute", "isSelfDeaf", "addChangeListener", "removeChangeListener"]);
        return complete ? { voiceStates, mediaEngine } : null;
    } catch (error) {
        logger.error("Discord voice modules could not be resolved", error);
        return null;
    }
}

function absoluteUrl(url: string): string {
    return url.startsWith("/") ? `${location.origin}${url}` : url;
}

function snapshot(voice: DiscordVoice): object {
    const self = { muted: voice.mediaEngine.isSelfMute(), deafened: voice.mediaEngine.isSelfDeaf() };
    const channelId = SelectedChannelStore.getVoiceChannelId();
    const channel = channelId ? ChannelStore.getChannel(channelId) : null;
    if (!channel) return { type: "state", inCall: false, ...self };

    const guildId: string | null = channel.guild_id ?? null;
    const guild = guildId ? GuildStore.getGuild(guildId) : null;
    const participants = Object.values(voice.voiceStates.getVoiceStatesForChannel(channel.id)).map(state => {
        const user = UserStore.getUser(state.userId);
        const nickname = guildId ? GuildMemberStore.getNick(guildId, state.userId) : null;
        return {
            id: state.userId,
            name: nickname ?? user?.globalName ?? user?.username ?? "Unknown",
            avatar: absoluteUrl(user?.getAvatarURL(guildId ?? undefined, 64) ?? ""),
            speaking: speakingUserIds.has(state.userId),
            muted: state.mute || state.selfMute,
            deafened: state.deaf || state.selfDeaf
        };
    });

    return {
        type: "state",
        inCall: true,
        channel: channel.name || "Direct call",
        guildName: guild?.name ?? "",
        guildIcon: guild?.icon ? `https://cdn.discordapp.com/icons/${guild.id}/${guild.icon}.png?size=64` : "",
        selfId: UserStore.getCurrentUser()?.id ?? "",
        ...self,
        participants
    };
}

function publishNow(): void {
    publishQueued = false;
    if (!discord) return;
    try {
        const state = `${JSON.stringify(snapshot(discord))}\n`;
        if (state === publishedState) return;
        publishedState = state;
        Native.publish(state);
    } catch (error) {
        logger.error("Voice state could not be published", error);
    }
}

function schedulePublish(): void {
    if (!discord || publishQueued) return;
    publishQueued = true;
    queueMicrotask(publishNow);
}

export default definePlugin({
    name: "phosVoice",
    description: "Shares Discord's voice call and self mute with the phos desktop shell.",
    authors: [{ name: "phos", id: 0n }],

    flux: {
        VOICE_STATE_UPDATES: schedulePublish,
        RTC_CONNECTION_STATE: schedulePublish,
        VOICE_CHANNEL_SELECT() {
            speakingUserIds.clear();
            schedulePublish();
        },
        SPEAKING({ userId, speakingFlags }: { userId: string; speakingFlags: number; }) {
            if (speakingFlags > 0) speakingUserIds.add(userId);
            else speakingUserIds.delete(userId);
            schedulePublish();
        }
    },

    start() {
        discord = resolveDiscord();
        if (!discord) {
            logger.error("Voice bridge stays off: Discord voice modules were not found");
            return;
        }
        discord.mediaEngine.addChangeListener(schedulePublish);
        Native.connect();
        schedulePublish();
    },

    stop() {
        discord?.mediaEngine.removeChangeListener(schedulePublish);
        discord = null;
        publishQueued = false;
        publishedState = "";
        speakingUserIds.clear();
        Native.disconnect();
    }
});
