pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import "RelativeTime.js" as RelativeTime

Singleton {
    id: root

    property int readers: 0
    property int watchers: 0
    property var status: null
    property bool available: false
    property string copied: ""
    property string taildropNotice: ""

    readonly property var osIcons: ({ linux: "terminal", windows: "window", macos: "laptop_mac", ios: "phone_iphone", android: "android", tvos: "tv" })
    readonly property var stateLabels: ({
        Running: "Connected",
        Stopped: "Disconnected",
        Starting: "Connecting…",
        NeedsLogin: "Needs login",
        NeedsMachineAuth: "Waiting for approval"
    })
    readonly property string downloadDirectory: `${Quickshell.env("HOME")}/Downloads`
    readonly property string backendState: status?.BackendState ?? ""
    readonly property bool connected: backendState === "Running"
    readonly property string stateLabel: stateLabels[backendState] ?? "Tailscale is not running"
    readonly property string loginUrl: status?.AuthURL ?? ""
    readonly property string tailnetName: status?.CurrentTailnet?.Name ?? ""
    readonly property string devicesJson: {
        if (status === null)
            return "[]";
        const described = [device(status.Self ?? {}, true)].concat(Object.values(status.Peer ?? {}).map(peer => device(peer, false)));
        return JSON.stringify(described.sort((left, right) => (right.self - left.self) || (right.online - left.online) || left.name.localeCompare(right.name)));
    }
    readonly property var devices: JSON.parse(devicesJson)
    readonly property var thisDevice: devices.find(candidate => candidate.self) ?? null
    readonly property int totalCount: devices.length
    readonly property int onlineCount: devices.filter(candidate => candidate.online).length
    readonly property var exitNode: devices.find(candidate => candidate.exitNode) ?? null
    readonly property var exitNodeOptions: devices.filter(candidate => candidate.exitNodeOption)
    readonly property bool wanted: readers + watchers > 0

    onWantedChanged: {
        if (wanted)
            eventStream.request();
        else
            eventStream.stop();
    }

    function device(peer: var, isSelf: bool): var {
        const dnsName = String(peer.DNSName ?? "").replace(/\.$/, "");
        return {
            id: String(peer.ID ?? peer.PublicKey ?? dnsName),
            name: dnsName.split(".")[0] || peer.HostName || "unknown",
            dnsName: dnsName,
            icon: osIcons[String(peer.OS ?? "").toLowerCase()] ?? "devices",
            address: (peer.TailscaleIPs ?? [])[0] ?? "",
            online: isSelf ? connected : Boolean(peer.Online),
            self: isSelf,
            exitNode: Boolean(peer.ExitNode),
            exitNodeOption: Boolean(peer.ExitNodeOption),
            receivesFiles: !isSelf && peer.TaildropTarget === 1,
            lastSeen: String(peer.LastSeen ?? "")
        };
    }

    function presence(given: var): string {
        if (given.online)
            return given.address;
        const seen = RelativeTime.ago(RelativeTime.parse(given.lastSeen), Shell.now);
        return seen !== "" ? `Last seen ${seen}` : "Offline";
    }

    function find(name: string): var {
        return devices.find(candidate => candidate.name === name) ?? null;
    }

    function receive(text: string): void {
        available = true;
        try {
            status = JSON.parse(text);
        } catch (error) {
            status = null;
        }
    }

    function refresh(): void {
        reader.request();
    }

    function run(command: var, done: var): void {
        job.createObject(root, { command: command, done: done });
    }

    function announce(summary: string, body: string): void {
        Quickshell.execDetached(["notify-send", "--app-name", "Tailscale", "--icon", "network-vpn", summary, body]);
    }

    function files(count: int): string {
        return count === 1 ? "1 file" : `${count} files`;
    }

    function copy(text: string): void {
        if (text === "")
            return;
        Quickshell.execDetached(["wl-copy", "--", text]);
        copied = text;
        forgetCopy.restart();
    }

    function toggle(): void {
        run(["tailscale", connected ? "down" : "up"], () => refresh());
    }

    function setExitNode(target: var): void {
        run(["tailscale", "set", `--exit-node=${target?.address ?? ""}`], (exitCode, output, complaint) => {
            if (exitCode !== 0)
                announce("Exit node not changed", complaint.split("\n")[0]);
            refresh();
        });
    }

    function sendFiles(target: var, paths: var): void {
        const chosen = paths.map(path => String(path).trim().replace(/^~(?=\/|$)/, Quickshell.env("HOME"))).filter(Boolean);
        if (!target || chosen.length === 0)
            return;
        taildropNotice = `Sending ${files(chosen.length)} to ${target.name}…`;
        run(["tailscale", "file", "cp", "--", ...chosen, `${target.name}:`], (exitCode, output, complaint) => {
            taildropNotice = exitCode === 0 ? `Sent ${files(chosen.length)} to ${target.name}` : `Sending to ${target.name} failed`;
            announce(taildropNotice, exitCode === 0 ? "" : complaint.split("\n")[0]);
        });
    }

    function chooseFiles(target: var): void {
        if (!target || chooser.running)
            return;
        chooser.target = target;
        chooser.running = true;
    }

    function receiveFiles(): void {
        taildropNotice = "Checking the inbox…";
        run(["tailscale", "file", "get", "--verbose", "--conflict=rename", downloadDirectory], (exitCode, output, complaint) => {
            const moved = Number(`${output}\n${complaint}`.match(/moved (\d+)\//)?.[1] ?? 0);
            if (exitCode !== 0)
                taildropNotice = complaint.split("\n")[0] || "The inbox could not be read";
            else
                taildropNotice = moved > 0 ? `${files(moved)} saved to Downloads` : "No files waiting";
            if (exitCode !== 0 || moved > 0)
                announce("Taildrop", taildropNotice);
        });
    }

    Timer {
        id: forgetCopy
        interval: 1600
        onTriggered: root.copied = ""
    }

    CoalescingProcess {
        id: reader
        command: ["tailscale", "status", "--json"]
        stdout: StdioCollector {
            onStreamFinished: root.receive(text)
        }
    }

    CoalescingProcess {
        id: eventStream
        command: ["tailscale", "debug", "watch-ipn", "--initial"]
        stdout: SplitParser {
            onRead: root.refresh()
        }
        onRunningChanged: {
            if (!running && root.wanted)
                root.refresh();
        }
    }

    FileView {
        path: "/run/tailscale/tailscaled.sock"
        preload: false
        printErrors: false
        watchChanges: root.wanted
        onFileChanged: {
            if (root.wanted)
                eventStream.request();
        }
    }

    Component {
        id: job

        Command {}
    }

    Process {
        id: chooser

        property var target: null

        command: ["zenity", "--file-selection", "--multiple", "--separator=\n", `--title=Send to ${target?.name ?? ""}`]
        stdout: StdioCollector {
            onStreamFinished: root.sendFiles(chooser.target, text.split("\n"))
        }
    }

    IpcHandler {
        target: "tailscale"

        function toggle(): void {
            root.toggle();
        }

        function exitNode(name: string): void {
            root.setExitNode(root.find(name));
        }

        function copyAddress(name: string): void {
            root.copy(root.find(name)?.address ?? "");
        }

        function copyName(name: string): void {
            root.copy(root.find(name)?.dnsName ?? "");
        }

        function send(name: string): void {
            root.chooseFiles(root.find(name));
        }

        function receiveFiles(): void {
            root.receiveFiles();
        }
    }
}
