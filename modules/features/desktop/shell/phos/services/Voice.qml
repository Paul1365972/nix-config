pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    readonly property string runtimeDirectory: Quickshell.env("XDG_RUNTIME_DIR") || "/tmp"
    property Socket peer: null
    property var snapshot: null

    readonly property bool inCall: peer !== null && snapshot !== null
        && Boolean(snapshot.inCall ?? (snapshot.channel || (snapshot.participants ?? []).length > 0))
    readonly property string channel: inCall ? (snapshot.channel ?? "") : ""
    readonly property string guildName: inCall ? (snapshot.guildName ?? "") : ""
    readonly property string guildIcon: inCall ? (snapshot.guildIcon ?? "") : ""
    readonly property string selfId: inCall ? String(snapshot.selfId ?? "") : ""
    readonly property bool muted: inCall && Boolean(snapshot.muted)
    readonly property bool deafened: inCall && Boolean(snapshot.deafened)
    readonly property var participants: {
        if (!inCall)
            return [];
        const everyone = (snapshot.participants ?? []).map(entry => {
            const id = String(entry.id ?? "");
            return {
                id: id,
                name: entry.name ?? "Unknown",
                avatar: entry.avatar ?? "",
                speaking: Boolean(entry.speaking),
                muted: Boolean(entry.muted),
                deafened: Boolean(entry.deafened),
                self: Boolean(entry.self) || (id !== "" && id === selfId)
            };
        });
        return everyone.filter(entry => entry.self).concat(everyone.filter(entry => !entry.self));
    }
    readonly property int count: participants.length

    function receive(connection: Socket, line: string): void {
        let message = null;
        try {
            message = JSON.parse(line);
        } catch (error) {
            return;
        }
        if (message === null || typeof message !== "object" || (message.type !== undefined && message.type !== "state"))
            return;
        peer = connection;
        snapshot = message;
    }

    function drop(connection: Socket): void {
        if (peer !== connection)
            return;
        peer = null;
        snapshot = null;
    }

    function runShortcut(action: string): void {
        if (!inCall)
            return;
        vesktop.write(`run-shortcut ${action}\n`);
        vesktop.flush();
    }

    function toggleMute(): void {
        runShortcut("toggleMute");
    }

    function toggleDeafen(): void {
        runShortcut("toggleDeafen");
    }

    Socket {
        id: vesktop

        path: `${root.runtimeDirectory}/vesktop.sock`
        connected: root.peer !== null
        parser: SplitParser {
            onRead: reply => {
                if (reply !== "ok")
                    console.warn(`Vesktop refused a shortcut: ${reply}`);
            }
        }
    }

    Socket {
        id: discord

        path: `${root.runtimeDirectory}/phos-voice-discord.sock`
        connected: !Settings.isGreeter
        parser: SplitParser {
            onRead: line => root.receive(discord, line)
        }
        onConnectionStateChanged: {
            if (!connected)
                root.drop(discord);
        }
    }

    SocketServer {
        active: !Settings.isGreeter
        path: `${root.runtimeDirectory}/phos-voice.sock`
        handler: Component {
            Socket {
                id: connection

                parser: SplitParser {
                    onRead: line => root.receive(connection, line)
                }
                onConnectionStateChanged: {
                    if (!connected)
                        root.drop(connection);
                }
            }
        }
    }

    IpcHandler {
        target: "voice"

        function mute(): void {
            root.toggleMute();
        }

        function deafen(): void {
            root.toggleDeafen();
        }
    }
}
