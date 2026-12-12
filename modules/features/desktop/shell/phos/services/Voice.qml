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

    readonly property bool linked: snapshot !== null
    readonly property bool inCall: linked && Boolean(snapshot.inCall)
    readonly property string channel: inCall ? (snapshot.channel ?? "") : ""
    readonly property string guildName: inCall ? (snapshot.guildName ?? "") : ""
    readonly property string guildIcon: inCall ? (snapshot.guildIcon ?? "") : ""
    readonly property string selfId: inCall ? String(snapshot.selfId ?? "") : ""
    readonly property bool muted: linked && Boolean(snapshot.muted)
    readonly property bool deafened: linked && Boolean(snapshot.deafened)
    readonly property var participants: {
        if (!inCall)
            return [];
        return (snapshot.participants ?? []).map(entry => {
            const id = String(entry.id ?? "");
            const self = Boolean(entry.self) || (id !== "" && id === selfId);
            const isDeafened = self ? deafened : Boolean(entry.deafened);
            const isMuted = self ? muted : Boolean(entry.muted);
            return {
                id: id,
                name: entry.name ?? "Unknown",
                avatar: entry.avatar ?? "",
                speaking: !isDeafened && !isMuted && Boolean(entry.speaking),
                muted: isMuted,
                deafened: isDeafened,
                self: self
            };
        });
    }
    readonly property var selfEntry: participants.find(entry => entry.self) ?? null
    readonly property var others: participants.filter(entry => !entry.self)
    readonly property int count: inCall ? others.length + 1 : 0

    signal muteSwitched
    signal unreachable

    function receive(connection: Socket, line: string): void {
        let message = null;
        try {
            message = JSON.parse(line);
        } catch (error) {
            return;
        }
        if (message === null || typeof message !== "object" || (message.type !== undefined && message.type !== "state"))
            return;
        const wasLinked = linked;
        const wasMuted = muted;
        const wasDeafened = deafened;
        peer = connection;
        snapshot = message;
        if (wasLinked && (muted !== wasMuted || deafened !== wasDeafened))
            muteSwitched();
    }

    function drop(connection: Socket): void {
        if (peer !== connection)
            return;
        peer = null;
        snapshot = null;
    }

    function runShortcut(action: string): void {
        if (!vesktop.connected) {
            unreachable();
            return;
        }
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
