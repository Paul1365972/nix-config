// SPDX-License-Identifier: GPL-3.0-or-later

import { IpcMainInvokeEvent } from "electron";
import { rmSync } from "fs";
import { createConnection, createServer, Server, Socket } from "net";
import { join } from "path";

export interface VoiceCommand {
    mute?: boolean;
    deaf?: boolean;
}

const runtimeDirectory = process.env.XDG_RUNTIME_DIR ?? "/tmp";
const shellSocketPath = join(runtimeDirectory, "phos-voice.sock");
const discordSocketPath = join(runtimeDirectory, "phos-voice-discord.sock");

let server: Server | null = null;
const shells = new Set<Socket>();
let latestState: string | null = null;
let queuedCommands: VoiceCommand[] = [];
let deliverCommand: ((command: VoiceCommand | null) => void) | null = null;

function parseCommand(line: string): VoiceCommand | null {
    try {
        const message = JSON.parse(line);
        if (message?.type !== "command") return null;
        const command: VoiceCommand = {};
        if (typeof message.mute === "boolean") command.mute = message.mute;
        if (typeof message.deaf === "boolean") command.deaf = message.deaf;
        return command;
    } catch {
        return null;
    }
}

function dispatch(command: VoiceCommand): void {
    if (!deliverCommand) {
        queuedCommands.push(command);
        return;
    }
    const deliver = deliverCommand;
    deliverCommand = null;
    deliver(command);
}

function adopt(shell: Socket): void {
    let unfinishedLine = "";
    shells.add(shell);
    shell.setEncoding("utf8");
    if (latestState) shell.write(latestState);
    shell.on("data", (chunk: string) => {
        const lines = (unfinishedLine + chunk).split("\n");
        unfinishedLine = lines.pop() ?? "";
        for (const line of lines) {
            const command = parseCommand(line);
            if (command) dispatch(command);
        }
    });
    shell.on("error", () => shell.destroy());
    shell.on("close", () => shells.delete(shell));
}

export function connect(_event: IpcMainInvokeEvent): void {
    if (process.platform !== "linux" || server) return;
    rmSync(discordSocketPath, { force: true });
    server = createServer(adopt).listen(discordSocketPath);
    const shell = createConnection(shellSocketPath);
    shell.on("connect", () => adopt(shell));
    shell.on("error", () => shell.destroy());
}

export function disconnect(_event: IpcMainInvokeEvent): void {
    server?.close();
    server = null;
    for (const shell of shells) shell.destroy();
    shells.clear();
    latestState = null;
    queuedCommands = [];
    deliverCommand?.(null);
    deliverCommand = null;
}

export function publish(_event: IpcMainInvokeEvent, state: string): void {
    latestState = state;
    for (const shell of shells) shell.write(state);
}

export function nextCommand(_event: IpcMainInvokeEvent): Promise<VoiceCommand | null> {
    const queued = queuedCommands.shift();
    if (queued) return Promise.resolve(queued);
    deliverCommand?.(null);
    return new Promise(resolve => {
        deliverCommand = resolve;
    });
}
