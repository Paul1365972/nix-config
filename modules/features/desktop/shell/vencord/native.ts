// SPDX-License-Identifier: GPL-3.0-or-later

import { IpcMainInvokeEvent } from "electron";
import { createConnection, Socket } from "net";
import { join } from "path";

export interface VoiceCommand {
    mute?: boolean;
    deaf?: boolean;
}

const socketPath = join(process.env.XDG_RUNTIME_DIR ?? "/tmp", "phos-voice.sock");
const retryDelayMilliseconds = 3000;

let wanted = false;
let socket: Socket | null = null;
let retryTimer: NodeJS.Timeout | null = null;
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

function scheduleRetry(): void {
    if (!wanted || retryTimer) return;
    retryTimer = setTimeout(() => {
        retryTimer = null;
        open();
    }, retryDelayMilliseconds);
}

function open(): void {
    if (!wanted || socket) return;
    const connection = createConnection(socketPath);
    let unfinishedLine = "";
    socket = connection;
    connection.setEncoding("utf8");
    connection.on("connect", () => {
        if (latestState) connection.write(latestState);
    });
    connection.on("data", (chunk: string) => {
        const lines = (unfinishedLine + chunk).split("\n");
        unfinishedLine = lines.pop() ?? "";
        for (const line of lines) {
            const command = parseCommand(line);
            if (command) dispatch(command);
        }
    });
    connection.on("error", () => connection.destroy());
    connection.on("close", () => {
        if (socket === connection) socket = null;
        scheduleRetry();
    });
}

export function connect(_event: IpcMainInvokeEvent): void {
    if (process.platform !== "linux") return;
    wanted = true;
    open();
}

export function disconnect(_event: IpcMainInvokeEvent): void {
    wanted = false;
    latestState = null;
    queuedCommands = [];
    if (retryTimer) clearTimeout(retryTimer);
    retryTimer = null;
    socket?.destroy();
    socket = null;
    deliverCommand?.(null);
    deliverCommand = null;
}

export function publish(_event: IpcMainInvokeEvent, state: string): void {
    latestState = state;
    if (socket && !socket.connecting) socket.write(state);
}

export function nextCommand(_event: IpcMainInvokeEvent): Promise<VoiceCommand | null> {
    const queued = queuedCommands.shift();
    if (queued) return Promise.resolve(queued);
    deliverCommand?.(null);
    return new Promise(resolve => {
        deliverCommand = resolve;
    });
}
