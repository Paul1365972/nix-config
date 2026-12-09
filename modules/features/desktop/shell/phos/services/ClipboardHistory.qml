pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import "Paths.js" as Paths

Singleton {
    id: root

    readonly property string thumbnailDirectory: `${Quickshell.env("XDG_CACHE_HOME") || `${Quickshell.env("HOME")}/.cache`}/phos/cliphist`
    readonly property var picturePattern: /^\[\[ binary data (\S+ \S+) (\w+) (\d+)x(\d+) \]\]$/
    readonly property var linkPattern: /^[a-z][a-z0-9+.-]*:\/\/\S+$/i
    readonly property string pasteShortcut: `hl.dsp.send_shortcut({ mods = "CTRL", key = "V" })`
    readonly property int overlayReleaseDelay: 100
    readonly property int focusSettleDelay: 80

    property var entries: []
    property bool loaded: false
    property string listed: ""
    property string targetAddress: ""

    function refresh(): void {
        targetAddress = "";
        activeWindow.running = true;
        if (!caching.running)
            listing.running = true;
    }

    function matching(term: string, limit: int): var {
        const wanted = term.toLowerCase();
        return entries.filter(entry => entry.terms.includes(wanted)).slice(0, limit);
    }

    function read(line: string): var {
        const id = line.slice(0, line.indexOf("\t"));
        const body = line.slice(id.length + 1);
        const picture = picturePattern.exec(body);
        if (picture === null)
            return { id: id, line: line, title: body, icon: linkPattern.test(body) ? "link" : "notes", terms: body.toLowerCase() };
        const [, size, format, width, height] = picture;
        const file = `${id}.${format}`;
        return {
            id: id,
            line: line,
            file: file,
            title: `${width} × ${height}`,
            detail: `${format.toUpperCase()}, ${size}`,
            icon: "image",
            picture: Paths.toUrl(`${thumbnailDirectory}/${file}`),
            pixels: Qt.size(Number(width), Number(height)),
            terms: `image ${format} ${width}x${height}`
        };
    }

    function paste(entry: var): void {
        const refocus = targetAddress === "" ? "hl.dsp.no_op()" : `hl.dsp.focus({ window = "address:${targetAddress}" })`;
        Quickshell.execDetached(["sh", "-c", `
            cliphist decode "$1" | wl-copy &&
            sleep ${overlayReleaseDelay / 1000} && hyprctl dispatch "$2" &&
            sleep ${focusSettleDelay / 1000} && hyprctl dispatch "$3"
        `, "sh", entry.id, refocus, pasteShortcut]);
    }

    function copy(entry: var): void {
        Quickshell.execDetached(["sh", "-c", `cliphist decode "$1" | wl-copy`, "sh", entry.id]);
    }

    function remove(entry: var): void {
        Quickshell.execDetached(["sh", "-c", `printf '%s' "$1" | cliphist delete`, "sh", entry.line]);
        if (entry.file !== undefined)
            Quickshell.execDetached(["rm", "--force", "--", `${thumbnailDirectory}/${entry.file}`]);
        entries = entries.filter(candidate => candidate.id !== entry.id);
    }

    Process {
        id: activeWindow
        command: ["hyprctl", "activewindow", "-j"]
        stdout: StdioCollector {
            onStreamFinished: root.targetAddress = text.startsWith("{") ? JSON.parse(text).address ?? "" : ""
        }
    }

    Process {
        id: listing
        command: ["cliphist", "list"]
        stdout: StdioCollector {
            onStreamFinished: {
                if (text === root.listed) {
                    root.loaded = true;
                    return;
                }
                root.listed = text;
                caching.found = text.split("\n").filter(line => line.includes("\t")).map(line => root.read(line));
                caching.running = true;
            }
        }
    }

    Process {
        id: caching

        property var found: []

        command: ["sh", "-c", `
            mkdir -p "$1" && cd "$1" || exit
            shift
            for name; do
                if [ ! -s "$name" ] && cliphist decode "\${name%.*}" > "$name.$$"; then
                    mv -- "$name.$$" "$name"
                fi
            done
            for file in *; do
                case " $* " in
                    *" $file "*) ;;
                    *) rm -f -- "$file" ;;
                esac
            done
        `, "sh", root.thumbnailDirectory, ...found.filter(entry => entry.file !== undefined).map(entry => entry.file)]
        onExited: {
            root.entries = found;
            root.loaded = true;
        }
    }
}
