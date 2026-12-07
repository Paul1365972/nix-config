pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import "Duration.js" as Duration

Singleton {
    id: root

    readonly property string directory: `${Quickshell.env("HOME")}/Videos/Recordings`
    readonly property var audioSources: ({
        none: { icon: "volume_off", label: "Without sound", arguments: [] },
        system: { icon: "volume_up", label: "With system sound", arguments: ["--audio", "--audio-device", "@DEFAULT_MONITOR@"] },
        microphone: { icon: "mic", label: "With the microphone", arguments: ["--audio"] }
    })
    readonly property var targets: ["region", "screen"]
    readonly property int interrupt: 2
    readonly property int startupSeconds: 3

    property string file: ""
    property string audio: "none"
    property var area: []
    property ShellScreen screen: null
    property date startedAt: new Date()
    property bool hardwareEncoding: true
    property bool stopRequested: false

    readonly property bool selecting: selector.running
    readonly property bool recording: recorder.running
    readonly property bool busy: selecting || recording
    readonly property int elapsedSeconds: recording ? secondsSince(clock.date) : 0
    readonly property string elapsedText: Duration.clock(elapsedSeconds)

    function secondsSince(moment: date): int {
        return Math.max(0, Math.floor((moment.getTime() - startedAt.getTime()) / 1000));
    }

    function record(target: string, sound: string): string {
        if (!targets.includes(target))
            return `unknown target, it records: ${targets.join(", ")}`;
        if (!(sound in audioSources))
            return `unknown sound, it offers: ${Object.keys(audioSources).join(", ")}`;
        if (busy)
            return "already recording";
        audio = sound;
        screen = Shell.focusedScreen;
        if (target === "screen")
            begin(["--output", screen?.name ?? ""]);
        else
            selector.running = true;
        return "";
    }

    function begin(recordedArea: var): void {
        area = recordedArea;
        file = `${directory}/${Qt.formatDateTime(new Date(), "yyyy-MM-dd_HH-mm-ss")}.mp4`;
        job.createObject(root, { command: ["mkdir", "--parents", directory], done: () => recorder.running = true });
    }

    function stop(): void {
        stopRequested = true;
        selector.running = false;
        recorder.signal(interrupt);
    }

    function toggle(target: string, sound: string): string {
        if (!busy)
            return record(target, sound);
        stop();
        return "";
    }

    function recognizeText(): void {
        Quickshell.execDetached(["recognize-text"]);
    }

    function finish(exitCode: int, complaint: string): void {
        const notice = ["notify-send", "--app-name", "Screen recording"];
        if (exitCode !== 0 && hardwareEncoding && !stopRequested && secondsSince(new Date()) < startupSeconds) {
            hardwareEncoding = false;
            Qt.callLater(() => recorder.running = true);
            return;
        }
        if (exitCode !== 0) {
            Quickshell.execDetached([...notice, "--icon", "dialog-error", "Recording failed", complaint.split("\n").pop() || `wl-screenrec exited with ${exitCode}`]);
            return;
        }
        const saved = file;
        const length = Duration.clock(secondsSince(new Date()));
        job.createObject(root, {
            command: [...notice, "--icon", "video-x-generic", "--action", "open=Open", "--action", "folder=Show in folder", "Recording saved", `${saved.split("/").pop()} · ${length}`],
            done: (code, chosen) => {
                if (chosen === "open")
                    Quickshell.execDetached(["xdg-open", saved]);
                else if (chosen === "folder")
                    Quickshell.execDetached(["dbus-send", "--session", "--type=method_call", "--dest=org.freedesktop.FileManager1", "/org/freedesktop/FileManager1", "org.freedesktop.FileManager1.ShowItems", `array:string:file://${encodeURI(saved)}`, "string:"]);
            }
        });
    }

    SystemClock {
        id: clock
        enabled: root.recording
        precision: SystemClock.Seconds
    }

    Process {
        id: selector
        command: ["slurp", "-d"]
        stdout: StdioCollector {
            onStreamFinished: {
                if (text.trim() !== "")
                    root.begin(["--geometry", text.trim()]);
            }
        }
    }

    Process {
        id: recorder
        command: ["wl-screenrec", ...(root.hardwareEncoding ? [] : ["--no-hw"]), "--filename", root.file, ...root.area, ...root.audioSources[root.audio].arguments]
        stderr: StdioCollector { id: complaint }
        onStarted: {
            root.startedAt = new Date();
            root.stopRequested = false;
        }
        onExited: exitCode => root.finish(exitCode, complaint.text.trim())
    }

    Component {
        id: job

        Command {}
    }

    ActivitySource {
        active: root.recording
        activity: ({
            id: "recording", icon: "radio_button_checked", label: "Recording", detail: root.audioSources[root.audio].label,
            tone: "error", urgency: 3, startedAt: root.startedAt.getTime(),
            primary: { icon: "stop_circle", label: "Stop", run: () => root.stop() }
        })
    }

    IpcHandler {
        target: "capture"

        function record(target: string, sound: string): string { return root.record(target, sound); }
        function toggle(target: string, sound: string): string { return root.toggle(target, sound); }
        function stop(): void { root.stop(); }
        function text(): void { root.recognizeText(); }
        function state(): string {
            return JSON.stringify({ recording: root.recording, selecting: root.selecting, file: root.file, audio: root.audio, elapsed: root.elapsedText });
        }
    }
}
