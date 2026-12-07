pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    readonly property string windowsEntry: "auto-windows"
    readonly property var generationPattern: /^nixos-generation-(\d+)(?:-specialisation-(.+?))?(?:-[a-z0-9]+)?\.(?:efi|conf)$/

    property var entries: []
    property int generation: 0

    readonly property var generations: entries
        .map(entry => ({ entry: entry, parts: generationPattern.exec(entry) }))
        .filter(candidate => candidate.parts !== null && candidate.parts[2] === undefined)
        .map(candidate => ({ entry: candidate.entry, number: Number(candidate.parts[1]) }))
        .sort((left, right) => right.number - left.number)
    readonly property var previousGeneration: generations.find(candidate => generation > 0 && candidate.number < generation) ?? null
    readonly property var restartTargets: [
        { key: "windows", label: "Windows", detail: "Restart into Windows", icon: "sports_esports", available: entries.includes(windowsEntry) },
        { key: "firmware", label: "Firmware", detail: "Restart into firmware setup", icon: "memory", available: true },
        {
            key: "previous",
            label: previousGeneration ? `Generation ${previousGeneration.number}` : "Previous generation",
            detail: "Restart into the previous NixOS generation",
            icon: "history",
            available: previousGeneration !== null
        }
    ].filter(target => target.available)

    Component.onCompleted: refresh()

    function refresh(): void {
        loaderEntries.running = true;
        profile.running = true;
    }

    function lock(): void {
        Quickshell.execDetached(["loginctl", "lock-session"]);
    }

    function sleep(): void {
        Quickshell.execDetached(["systemctl", "suspend"]);
    }

    function logOut(): void {
        Quickshell.execDetached(["uwsm", "stop"]);
    }

    function restart(): void {
        Quickshell.execDetached(["systemctl", "reboot"]);
    }

    function shutDown(): void {
        Quickshell.execDetached(["systemctl", "poweroff"]);
    }

    function restartIntoEntry(entry: string): void {
        Quickshell.execDetached(["systemctl", "reboot", `--boot-loader-entry=${entry}`]);
    }

    function restartInto(key: string): string {
        if (!restartTargets.some(target => target.key === key))
            return `unavailable, this machine offers: ${restartTargets.map(target => target.key).join(", ") || "nothing"}`;
        if (key === "firmware")
            Quickshell.execDetached(["systemctl", "reboot", "--firmware-setup"]);
        else
            restartIntoEntry(key === "windows" ? windowsEntry : previousGeneration.entry);
        return "";
    }

    Process {
        id: loaderEntries
        command: ["busctl", "--json=short", "get-property", "org.freedesktop.login1", "/org/freedesktop/login1", "org.freedesktop.login1.Manager", "BootLoaderEntries"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    root.entries = JSON.parse(text).data ?? [];
                } catch (error) {
                    root.entries = [];
                }
            }
        }
    }

    Process {
        id: profile
        command: ["readlink", "/nix/var/nix/profiles/system"]
        stdout: StdioCollector {
            onStreamFinished: root.generation = Number(/^system-(\d+)-link$/.exec(text.trim())?.[1] ?? 0)
        }
    }
}
