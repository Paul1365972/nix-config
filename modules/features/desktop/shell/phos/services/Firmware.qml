pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property int watchers: 0
    property var updates: []
    property bool answered: false
    property date checkedAt: new Date(0)

    readonly property alias checking: reader.running
    readonly property int staleAfter: 30 * 60 * 1000

    onWatchersChanged: {
        if (watchers > 0 && Date.now() - checkedAt.getTime() > staleAfter)
            check();
    }

    function receive(text: string): void {
        checkedAt = new Date();
        try {
            updates = (JSON.parse(text).Devices ?? [])
                .filter(device => (device.Releases ?? []).length > 0)
                .map(device => ({ name: device.Name ?? "Unnamed device", current: device.Version ?? "", next: device.Releases[0].Version ?? "" }));
            answered = true;
        } catch (error) {
            updates = [];
            answered = false;
        }
    }

    function check(): void {
        reader.running = true;
    }

    function install(): void {
        Quickshell.execDetached(["uwsm", "app", "--", "kitty", "--hold", "fwupdmgr", "update"]);
    }

    Process {
        id: reader
        command: ["sh", "-c", "command -v fwupdmgr > /dev/null && exec fwupdmgr get-updates --json"]
        stdout: StdioCollector {
            onStreamFinished: root.receive(text)
        }
    }
}
