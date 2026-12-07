pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Mpris
import "LyricsModel.js" as LyricsModel

Singleton {
    id: root

    property int readers: 0
    property int permits: 0
    property var held: ({ key: "", record: null })
    property string absentKey: ""
    property string pendingKey: ""
    property string failedKey: ""
    property real position: 0

    readonly property string directory: `${Quickshell.env("HOME")}/.cache/phos/lyrics`
    readonly property real lead: 0.25
    readonly property MprisPlayer player: Media.player
    readonly property string title: (player?.trackTitle ?? "").trim()
    readonly property string artist: (player?.trackArtist ?? "").trim()
    readonly property string album: (player?.trackAlbum ?? "").trim()
    readonly property real length: player?.lengthSupported ? player.length : 0
    readonly property bool playing: player?.isPlaying ?? false
    readonly property string trackKey: readers > 0 && title !== "" && artist !== ""
        ? Qt.md5([artist, title, album, Math.round(length)].join("\n").toLowerCase())
        : ""

    readonly property var record: held.key === trackKey ? held.record : null
    readonly property var lines: LyricsModel.lines(record, length)
    readonly property bool approximate: lines.length > 0 && record.synced === ""
    readonly property int index: LyricsModel.indexAt(lines, position + lead)
    readonly property real wait: index + 1 < lines.length ? (lines[index + 1].time - lead - position) / Math.max(0.1, player?.rate ?? 1) : 1
    readonly property bool lookupDue: trackKey !== "" && record === null && absentKey === trackKey && permits > 0 && pendingKey !== trackKey && failedKey !== trackKey
    readonly property string phase: {
        if (trackKey === "" && title !== "")
            return "none";
        if (trackKey === "")
            return "idle";
        if (record !== null)
            return lines.length > 0 ? "lyrics" : record.instrumental ? "instrumental" : "none";
        if (absentKey !== trackKey)
            return "loading";
        return permits === 0 ? "consent" : failedKey === trackKey ? "failed" : "loading";
    }

    onLinesChanged: position = player?.position ?? 0

    function file(key: string): string {
        return `${directory}/${key}.json`;
    }

    function hold(key: string, record: var): void {
        if (key === trackKey)
            held = { key: key, record: record };
    }

    function store(key: string, record: var): void {
        writer.path = file(key);
        writer.setText(JSON.stringify(record));
        hold(key, record);
        pendingKey = "";
    }

    function fail(key: string): void {
        failedKey = key;
        pendingKey = "";
    }

    function ask(path: string, answered: var, failed: var): void {
        const request = new XMLHttpRequest();
        request.onreadystatechange = () => {
            if (request.readyState !== XMLHttpRequest.DONE)
                return;
            try {
                answered(request.status, request.status === 200 ? JSON.parse(request.responseText) : null);
            } catch (error) {
                failed();
            }
        };
        request.open("GET", `${LyricsModel.origin}/${path}`);
        request.setRequestHeader("User-Agent", LyricsModel.agent);
        request.send();
    }

    function lookUp(): void {
        const key = trackKey;
        const track = { title: title, artist: artist, album: album, duration: length };
        pendingKey = key;
        ask(`get?${LyricsModel.query(track)}`, (status, body) => {
            if (status === 200)
                store(key, LyricsModel.record(body));
            else if (status === 404)
                ask(`search?${LyricsModel.query({ title: track.title, artist: track.artist, album: "", duration: 0 })}`, (searchStatus, results) => {
                    if (searchStatus === 200)
                        store(key, LyricsModel.best(results, track.duration));
                    else
                        fail(key);
                }, () => fail(key));
            else
                fail(key);
        }, () => fail(key));
    }

    Timer {
        interval: 800
        running: root.lookupDue
        onTriggered: root.lookUp()
    }

    Timer {
        interval: Math.max(20, Math.min(1000, root.wait * 1000))
        running: root.readers > 0 && root.lines.length > 0 && root.playing
        repeat: true
        triggeredOnStart: true
        onTriggered: root.position = root.player.position
    }

    Connections {
        target: root.player

        function onPositionChanged(): void {
            root.position = root.player.position;
        }
    }

    FileView {
        path: root.trackKey !== "" ? root.file(root.trackKey) : ""
        printErrors: false
        onLoaded: {
            try {
                root.hold(root.trackKey, JSON.parse(text()));
            } catch (error) {
                root.absentKey = root.trackKey;
            }
        }
        onLoadFailed: root.absentKey = root.trackKey
    }

    FileView {
        id: writer
        preload: false
        printErrors: false
    }
}
