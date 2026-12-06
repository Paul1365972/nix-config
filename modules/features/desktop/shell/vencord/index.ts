// SPDX-License-Identifier: GPL-3.0-or-later

import { Logger } from "@utils/Logger";
import definePlugin, { PluginNative } from "@utils/types";
import { findByProps, findStore } from "@webpack";
import { ChannelStore, GuildMemberStore, GuildStore, SelectedChannelStore, UserStore } from "@webpack/common";

import type { VoiceCommand } from "./native";

interface VoiceState {
    userId: string;
    mute: boolean;
    selfMute: boolean;
    deaf: boolean;
    selfDeaf: boolean;
}

interface DiscordVoice {
    voiceStates: { getVoiceStatesForChannel(channelId: string): Record<string, VoiceState>; };
    mediaEngine: { isSelfMute(): boolean; isSelfDeaf(): boolean; };
    voiceActions: { toggleSelfMute(): void; toggleSelfDeaf(): void; };
}

const Native = VencordNative.pluginHelpers.phosVoice as PluginNative<typeof import("./native")>;
const logger = new Logger("phosVoice");
const publishDelayMilliseconds = 40;
const speakingUserIds = new Set<string>();

let discord: DiscordVoice | null = null;
let publishTimer: ReturnType<typeof setTimeout> | null = null;

function hasMethods(candidate: unknown, methods: string[]): boolean {
    return candidate != null && methods.every(method => typeof (candidate as Record<string, unknown>)[method] === "function");
}

function resolveDiscord(): DiscordVoice | null {
    try {
        const voiceStates = findStore("VoiceStateStore");
        const mediaEngine = findStore("MediaEngineStore");
        const voiceActions = findByProps("toggleSelfMute", "toggleSelfDeaf");
        const complete = hasMethods(voiceStates, ["getVoiceStatesForChannel"])
            && hasMethods(mediaEngine, ["isSelfMute", "isSelfDeaf"])
            && hasMethods(voiceActions, ["toggleSelfMute", "toggleSelfDeaf"]);
        return complete ? { voiceStates, mediaEngine, voiceActions } : null;
    } catch (error) {
        logger.error("Discord voice modules could not be resolved", error);
        return null;
    }
}

function absoluteUrl(url: string): string {
    return url.startsWith("/") ? `${location.origin}${url}` : url;
}

function snapshot(voice: DiscordVoice): object {
    const channelId = SelectedChannelStore.getVoiceChannelId();
    const channel = channelId ? ChannelStore.getChannel(channelId) : null;
    if (!channel) return { type: "state", inCall: false };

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
        muted: voice.mediaEngine.isSelfMute(),
        deafened: voice.mediaEngine.isSelfDeaf(),
        participants
    };
}

function publishNow(): void {
    publishTimer = null;
    if (!discord) return;
    try {
        Native.publish(`${JSON.stringify(snapshot(discord))}\n`);
    } catch (error) {
        logger.error("Voice state could not be published", error);
    }
}

function schedulePublish(): void {
    if (!discord || publishTimer) return;
    publishTimer = setTimeout(publishNow, publishDelayMilliseconds);
}

function applyCommand(command: VoiceCommand): void {
    if (!discord) return;
    if (typeof command.mute === "boolean" && command.mute !== discord.mediaEngine.isSelfMute())
        discord.voiceActions.toggleSelfMute();
    if (typeof command.deaf === "boolean" && command.deaf !== discord.mediaEngine.isSelfDeaf())
        discord.voiceActions.toggleSelfDeaf();
}

async function relayCommands(): Promise<void> {
    for (let command = await Native.nextCommand(); command; command = await Native.nextCommand()) {
        try {
            applyCommand(command);
        } catch (error) {
            logger.error("Voice command failed", error);
        }
    }
}

export default definePlugin({
    name: "phosVoice",
    description: "Shares the current voice call with the phos desktop shell and takes mute and deafen commands from it.",
    authors: [{ name: "phos", id: 0n }],

    flux: {
        VOICE_STATE_UPDATES: schedulePublish,
        AUDIO_TOGGLE_SELF_MUTE: schedulePublish,
        AUDIO_TOGGLE_SELF_DEAF: schedulePublish,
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
        Native.connect();
        schedulePublish();
        void relayCommands();
    },

    stop() {
        discord = null;
        if (publishTimer) clearTimeout(publishTimer);
        publishTimer = null;
        speakingUserIds.clear();
        Native.disconnect();
    }
});
