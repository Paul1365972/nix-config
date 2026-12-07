pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import "Paths.js" as Paths

Singleton {
    id: root

    property alias items: store.items
    property bool open: false

    readonly property int capacity: 48
    readonly property int count: items.length
    readonly property var paths: items.map(item => item.path)

    onOpenChanged: {
        if (open)
            survey();
    }

    function park(urls: var): int {
        const fresh = Array.from(new Set(Array.from(urls, Paths.fromUrl)))
            .filter(path => path !== "" && !paths.includes(path))
            .slice(0, capacity - count);
        if (fresh.length > 0) {
            items = items.concat(fresh.map(path => ({ path: path, folder: false })));
            survey();
        }
        return fresh.length;
    }

    function remove(path: string): void {
        items = items.filter(item => item.path !== path);
    }

    function clear(): void {
        items = [];
    }

    function survey(): void {
        const asked = paths;
        if (asked.length === 0)
            return;
        job.createObject(root, {
            command: ["find", ...asked, "-maxdepth", "0", "-printf", "%y\t%p\n"],
            done: (exitCode, output) => {
                if (exitCode > 1)
                    return;
                const kinds = {};
                for (const line of output.split("\n"))
                    kinds[line.slice(2)] = line[0];
                items = items.filter(item => !asked.includes(item.path) || kinds[item.path] !== undefined)
                    .map(item => ({ path: item.path, folder: asked.includes(item.path) ? kinds[item.path] === "d" : item.folder }));
            }
        });
    }

    function uriList(chosen: var): string {
        return chosen.map(path => `${Paths.toUrl(path)}\r\n`).join("");
    }

    function view(path: string): void {
        Quickshell.execDetached(["xdg-open", path]);
    }

    function copy(chosen: var): void {
        clipboard.createObject(root, { text: uriList(chosen) });
    }

    function send(device: var, chosen: var): void {
        const folders = items.filter(item => item.folder).map(item => item.path);
        Tailscale.sendFiles(device, chosen.filter(path => !folders.includes(path)));
    }

    Component {
        id: job

        Command {}
    }

    Component {
        id: clipboard

        Process {
            id: copier

            required property string text

            command: ["wl-copy", "--type", "text/uri-list"]
            stdinEnabled: true
            running: true
            onStarted: {
                write(text);
                stdinEnabled = false;
            }
            onExited: destroy()
        }
    }

    StateFile {
        name: "shelf"

        JsonAdapter {
            id: store
            property var items: []
        }
    }

    IpcHandler {
        target: "shelf"

        function toggle(): void { root.open = !root.open; }
        function add(path: string): int { return root.park([path]); }
        function clear(): void { root.clear(); }
    }
}
