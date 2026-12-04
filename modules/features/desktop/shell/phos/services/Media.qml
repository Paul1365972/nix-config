pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Mpris

Singleton {
    id: root

    readonly property list<MprisPlayer> players: Mpris.players.values
    property MprisPlayer chosen: null
    readonly property MprisPlayer player: chosen && players.includes(chosen) ? chosen : players.find(candidate => candidate.isPlaying) ?? players[0] ?? null
    readonly property bool active: player !== null && player.playbackState !== MprisPlaybackState.Stopped

    function cycle(): void {
        if (players.length < 2)
            return;
        chosen = players[(players.indexOf(player) + 1) % players.length];
    }

    function format(seconds: real): string {
        const total = Math.max(0, Math.floor(seconds));
        const minutes = Math.floor(total / 60);
        return `${minutes}:${String(total % 60).padStart(2, "0")}`;
    }

    IpcHandler {
        target: "media"

        function toggle(): void {
            root.player?.togglePlaying();
        }

        function next(): void {
            root.player?.next();
        }

        function previous(): void {
            root.player?.previous();
        }
    }
}
