import QtQuick
import Quickshell
import Quickshell.Io

Process {
    id: root

    property var entries: []

    function matching(term: string, limit: int): var {
        const wanted = term.toLowerCase();
        return entries.filter(entry => entry.title.toLowerCase().includes(wanted)).slice(0, limit);
    }

    function copy(entry: var): void {
        Quickshell.execDetached(["sh", "-c", "printf '%s' \"$1\" | cliphist decode | wl-copy", "sh", entry.line]);
    }

    function remove(entry: var): void {
        Quickshell.execDetached(["sh", "-c", "printf '%s' \"$1\" | cliphist delete", "sh", entry.line]);
        entries = entries.filter(candidate => candidate.line !== entry.line);
    }

    command: ["cliphist", "list"]
    stdout: StdioCollector {
        onStreamFinished: root.entries = text.split("\n").filter(line => line.includes("\t")).map(line => {
            const body = line.slice(line.indexOf("\t") + 1);
            const image = body.startsWith("[[ binary data");
            return { line: line, title: image ? "Image" : body.replace(/\s+/g, " "), icon: image ? "image" : "notes" };
        })
    }
}
