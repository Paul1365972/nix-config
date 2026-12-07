import QtQuick
import Quickshell
import Quickshell.Io
import "Match.js" as Match

LauncherProvider {
    id: root

    readonly property string directory: `${Quickshell.env("HOME")}/Programming/`
    property var projects: []
    property bool loaded: false

    hint: loaded ? "No project matches" : ""
    results: !asked ? [] : projects
        .filter(path => Match.subsequence(path.slice(directory.length).toLowerCase(), term.toLowerCase()))
        .slice(0, 40)
        .map(path => {
            const parts = path.split("/");
            return { title: parts.pop(), detail: parts.pop(), icon: "folder_code", path: path };
        })

    function activate(result: var, alternate: bool): void {
        Quickshell.execDetached(alternate ? ["uwsm", "app", "--", "kitty", "--directory", result.path] : ["uwsm", "app", "--", "code", result.path]);
    }

    Process {
        running: root.asked && !root.loaded
        command: ["find", "-L", root.directory, "-mindepth", "2", "-maxdepth", "2", "-type", "d", "-not", "-name", ".*"]
        stdout: StdioCollector {
            onStreamFinished: {
                root.projects = text.trim().split("\n").filter(line => line !== "").sort();
                root.loaded = true;
            }
        }
    }
}
