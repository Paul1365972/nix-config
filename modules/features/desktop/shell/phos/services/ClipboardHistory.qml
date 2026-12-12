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

    property var entries: []
    property bool loaded: false
    property var listed: null
    property int deleting: 0

    function refresh(): void {
        listing.request();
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
            picture: "",
            pixels: Qt.size(Number(width), Number(height)),
            terms: `image ${format} ${width}x${height}`
        };
    }

    function copy(entry: var): void {
        Quickshell.execDetached(["sh", "-c", `cliphist decode "$1" | wl-copy`, "sh", entry.id]);
    }

    function remove(entry: var): void {
        entries = entries.filter(candidate => candidate.id !== entry.id);
        deleting++;
        deletion.createObject(root, {
            command: ["sh", "-c", `printf '%s' "$1" | cliphist delete`, "sh", entry.line],
            done: () => {
                if (--root.deleting === 0) {
                    root.listed = null;
                    root.refresh();
                }
            }
        });
    }

    Component {
        id: deletion

        Command {}
    }

    CoalescingProcess {
        id: listing
        command: ["cliphist", "list"]
        stdout: StdioCollector {
            onStreamFinished: {
                if (root.deleting > 0 || listing.outdated)
                    return;
                root.loaded = true;
                if (text === root.listed)
                    return;
                root.listed = text;
                root.entries = text.split("\n").filter(line => line.includes("\t")).map(line => root.read(line));
                caching.request();
            }
        }
    }

    CoalescingProcess {
        id: caching

        readonly property var files: root.entries.filter(entry => entry.file !== undefined).map(entry => entry.file)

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
        `, "sh", root.thumbnailDirectory, ...files]

        onSettled: {
            root.entries = root.entries.map(entry => entry.file === undefined ? entry :
                Object.assign({}, entry, { picture: Paths.toUrl(`${root.thumbnailDirectory}/${entry.file}`) }));
        }
    }
}
