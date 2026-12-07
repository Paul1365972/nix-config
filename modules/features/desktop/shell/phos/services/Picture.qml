pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import "Paths.js" as Paths

Singleton {
    id: root

    property alias source: store.source

    readonly property bool single: Paths.isPicture(source)
    readonly property string folder: source === "" ? "" : single ? Paths.folder(source) : source
    readonly property var nameFilters: Paths.pictures.map(extension => `*.${extension}`)

    function show(url: var): void {
        const path = Paths.fromUrl(url);
        if (path !== "")
            store.source = path;
    }

    function choose(folders: bool): void {
        if (chooser.running)
            return;
        chooser.folders = folders;
        chooser.running = true;
    }

    Process {
        id: chooser

        property bool folders: false

        command: ["zenity", "--file-selection", `--title=${folders ? "Choose a folder of pictures" : "Choose a picture"}`,
            `--filename=${root.folder || `${Quickshell.env("HOME")}/Pictures`}/`,
            folders ? "--directory" : `--file-filter=Pictures | ${root.nameFilters.join(" ")}`]
        stdout: StdioCollector {
            onStreamFinished: root.show(text)
        }
    }

    StateFile {
        name: "picture"

        JsonAdapter {
            id: store
            property string source: ""
        }
    }

    IpcHandler {
        target: "picture"

        function open(path: string): void { root.show(path); }
        function choose(): void { root.choose(false); }
        function chooseFolder(): void { root.choose(true); }
    }
}
