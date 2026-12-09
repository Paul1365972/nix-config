// SPDX-License-Identifier: GPL-3.0-or-later

import { IpcMainInvokeEvent } from "electron";
import { rmSync } from "fs";
import { createConnection, createServer, Server, Socket } from "net";
import { join } from "path";

const runtimeDirectory = process.env.XDG_RUNTIME_DIR ?? "/tmp";
const shellSocketPath = join(runtimeDirectory, "phos-voice.sock");
const discordSocketPath = join(runtimeDirectory, "phos-voice-discord.sock");

let server: Server | null = null;
const shells = new Set<Socket>();
let latestState: string | null = null;

function adopt(shell: Socket): void {
    shells.add(shell);
    if (latestState) shell.write(latestState);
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
}

export function publish(_event: IpcMainInvokeEvent, state: string): void {
    latestState = state;
    for (const shell of shells) shell.write(state);
}
