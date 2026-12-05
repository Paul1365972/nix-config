import QtQuick
import Quickshell
import Quickshell.Io
import qs.components

SearchOverlay {
    id: root

    property var entries: []

    name: "clipboard"
    icon: "content_paste"
    placeholder: "Search clipboard   ·   Shift+Delete removes"
    emptyText: entries.length ? "No match" : "Nothing copied yet"
    rowHeight: 48
    allowRemoval: true
    results: entries.filter(entry => entry.title.toLowerCase().includes(query.toLowerCase())).slice(0, 60)

    onSelected: entry => Quickshell.execDetached(["sh", "-c", "printf '%s' \"$1\" | cliphist decode | wl-copy", "sh", entry.line])
    onRemoveRequested: entry => {
        Quickshell.execDetached(["sh", "-c", "printf '%s' \"$1\" | cliphist delete", "sh", entry.line]);
        entries = entries.filter(candidate => candidate !== entry);
    }

    Process {
        running: true
        command: ["cliphist", "list"]
        stdout: StdioCollector {
            onStreamFinished: root.entries = text.split("\n").filter(line => line.includes("\t")).map(line => {
                const body = line.slice(line.indexOf("\t") + 1);
                const image = body.startsWith("[[ binary data");
                return { line, title: image ? "Image" : body.replace(/\s+/g, " "), icon: image ? "image" : "notes" };
            })
        }
    }
}
