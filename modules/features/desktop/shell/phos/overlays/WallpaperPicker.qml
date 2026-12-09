pragma ComponentBehavior: Bound

import QtQuick
import Qt.labs.folderlistmodel
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import qs.theme
import qs.services
import qs.components
import qs.desktop
import "../keybinds"
import "ImageHeader.js" as ImageHeader

Overlay {
    id: root

    property string filter: ""
    property bool slashed: false
    property bool positioned: false
    property int repeatRun: 0
    property real wheelRest: 0
    property string focusedPath: Wallpapers.path
    property var dimensions: null

    readonly property bool searching: slashed || filter !== ""
    readonly property bool covered: (Hyprland.monitorFor(screen)?.activeWorkspace?.toplevels.values.length ?? 0) > 0
    readonly property var library: {
        const list = [];
        for (let index = 0; index < Wallpapers.files.count; index++) {
            const name = Wallpapers.files.get(index, "fileName");
            list.push({ path: Wallpapers.files.get(index, "filePath"), name: name, title: name.replace(/\.[^.]+$/, "").replace(/[-_]+/g, " ") });
        }
        return list;
    }
    readonly property var entries: {
        const needle = filter.trim().toLowerCase();
        const all = [{ path: "", name: "", title: "Drawn backdrop" }].concat(library);
        return needle === "" ? all : all.filter(entry => entry.title.toLowerCase().includes(needle) || entry.name.toLowerCase().includes(needle));
    }
    readonly property var thumbnails: {
        const known = {};
        for (let index = 0; index < thumbnailFolder.count; index++)
            known[thumbnailFolder.get(index, "fileName").replace(/\.webp$/, "")] = true;
        return known;
    }
    readonly property var entry: strip.currentEntry
    readonly property string extension: entry && entry.name.includes(".") ? entry.name.split(".").pop().toUpperCase() : ""
    readonly property var size: dimensions && dimensions.path === entry?.path ? dimensions : null

    function place(): void {
        const index = entries.findIndex(candidate => candidate.path === focusedPath);
        if (!positioned && entries.length > 0) {
            positioned = true;
            const landing = Math.max(0, index);
            strip.jump(landing - Math.min(2, landing));
            strip.select(landing);
            return;
        }
        strip.jump(Math.max(0, index));
    }

    function browse(amount: int, repeated: bool): void {
        repeatRun = repeated ? repeatRun + 1 : 0;
        strip.step(amount * Math.min(4, 1 + Math.floor(repeatRun / 8)));
    }

    function shuffle(): void {
        const choices = entries.map((candidate, index) => index).filter(index => entries[index].path !== "" && index !== strip.current);
        if (choices.length > 0)
            strip.select(choices[Math.floor(Math.random() * choices.length)]);
    }

    function applyDesktop(): void {
        if (!entry)
            return;
        Wallpapers.commit(entry.path);
        Shell.active = "";
    }

    function applyLock(): void {
        if (entry)
            Look.setLockWallpaper(entry.path);
    }

    function press(event: var): void {
        const repeated = event.isAutoRepeat;
        const plain = (event.modifiers & (Qt.ControlModifier | Qt.AltModifier | Qt.MetaModifier)) === 0;
        event.accepted = true;
        switch (event.key) {
        case Qt.Key_Right:
        case Qt.Key_Down:
        case Qt.Key_Tab:
            browse(1, repeated);
            return;
        case Qt.Key_Left:
        case Qt.Key_Up:
        case Qt.Key_Backtab:
            browse(-1, repeated);
            return;
        case Qt.Key_PageDown:
            strip.step(5);
            return;
        case Qt.Key_PageUp:
            strip.step(-5);
            return;
        case Qt.Key_Home:
            strip.select(0);
            return;
        case Qt.Key_End:
            strip.select(entries.length - 1);
            return;
        case Qt.Key_Return:
        case Qt.Key_Enter:
            if (event.modifiers & Qt.ShiftModifier)
                applyLock();
            else
                applyDesktop();
            return;
        case Qt.Key_Backspace:
            if (filter === "")
                slashed = false;
            filter = filter.slice(0, -1);
            return;
        case Qt.Key_Escape:
            if (!searching) {
                event.accepted = false;
                return;
            }
            filter = "";
            slashed = false;
            return;
        }
        if (!plain || event.text.length !== 1 || event.text.charCodeAt(0) < 32) {
            event.accepted = false;
            return;
        }
        if (!searching && event.text === "/") {
            slashed = true;
            return;
        }
        if (!searching && (event.text === "j" || event.text === "k")) {
            browse(event.text === "j" ? 1 : -1, repeated);
            return;
        }
        if (!searching && event.text === "r") {
            shuffle();
            return;
        }
        filter += event.text;
    }

    name: "wallpapers"
    color: "transparent"

    onEntriesChanged: Qt.callLater(root.place)
    Component.onCompleted: Qt.callLater(root.place)
    Component.onDestruction: Wallpapers.clearPreview()

    Connections {
        target: strip
        function onCurrentChanged(): void {
            if (strip.currentEntry)
                root.focusedPath = strip.currentEntry.path;
            preview.restart();
        }
    }

    Timer {
        id: preview
        interval: 160
        onTriggered: {
            const path = root.entry?.path ?? "";
            Wallpapers.setPreview(path);
            measure.path = path;
        }
    }

    Timer {
        interval: 400
        running: true
        onTriggered: {
            if (root.library.some(candidate => !root.thumbnails[candidate.name]))
                Wallpapers.refreshThumbnails();
        }
    }

    FolderListModel {
        id: thumbnailFolder
        folder: `file://${Wallpapers.thumbnailDirectory}`
        nameFilters: ["*.webp"]
        showDirs: false
    }

    Connections {
        target: Wallpapers
        function onThumbnailsMade(): void {
            thumbnailFolder.folder = "";
            thumbnailFolder.folder = `file://${Wallpapers.thumbnailDirectory}`;
        }
    }

    FileView {
        id: measure
        printErrors: false
        onLoaded: {
            const size = ImageHeader.size(data());
            root.dimensions = size ? { path: path, width: size.width, height: size.height } : null;
        }
    }

    WallpaperLayer {
        anchors.fill: parent
        visible: root.covered
        screen: root.screen
    }

    Rectangle {
        anchors.fill: parent
        color: Qt.alpha(Theme.background, 0.16)
    }

    Rectangle {
        anchors { left: parent.left; right: parent.right; top: parent.top }
        height: parent.height * 0.34
        gradient: Gradient {
            GradientStop { position: 0; color: Qt.alpha(Theme.background, 0.7) }
            GradientStop { position: 1; color: Qt.alpha(Theme.background, 0) }
        }
    }

    Rectangle {
        anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
        height: parent.height * 0.46
        gradient: Gradient {
            GradientStop { position: 0; color: Qt.alpha(Theme.background, 0) }
            GradientStop { position: 0.55; color: Qt.alpha(Theme.background, 0.78) }
            GradientStop { position: 1; color: Qt.alpha(Theme.background, 0.94) }
        }
    }

    Item {
        id: keys
        anchors.fill: parent
        focus: true
        Keys.onPressed: event => root.press(event)

        WheelHandler {
            target: null
            onWheel: event => {
                if (event.pixelDelta.x !== 0 || event.pixelDelta.y !== 0) {
                    const delta = Math.abs(event.pixelDelta.x) > Math.abs(event.pixelDelta.y) ? event.pixelDelta.x : event.pixelDelta.y;
                    strip.glideBy(-delta / (strip.sliceWidth + strip.gap));
                    return;
                }
                root.wheelRest += event.angleDelta.y !== 0 ? event.angleDelta.y : event.angleDelta.x;
                while (Math.abs(root.wheelRest) >= 120) {
                    strip.step(root.wheelRest > 0 ? -1 : 1);
                    root.wheelRest -= Math.sign(root.wheelRest) * 120;
                }
            }
        }
    }

    WallpaperStrip {
        id: strip

        readonly property real middle: y + height / 2

        anchors { left: parent.left; right: parent.right }
        y: Math.round(parent.height * 0.44 - height / 2)
        height: Math.round(parent.height * 0.5)
        entries: root.entries
        thumbnails: root.thumbnails
        desktopPath: Wallpapers.path
        lockPath: Wallpapers.lockPath
        onActivated: root.applyDesktop()
    }

    Box {
        anchors { horizontalCenter: parent.horizontalCenter; top: parent.top; topMargin: Math.round(parent.height * 0.08) }
        visible: root.searching
        width: Math.max(260, query.implicitWidth + 76)
        height: 44
        radius: Theme.radiusFull
        color: Theme.surfaceHigh
        border.width: Math.max(1, Theme.borderWidth)
        border.color: Theme.accentInk

        Row {
            anchors { left: parent.left; leftMargin: 16; verticalCenter: parent.verticalCenter }
            spacing: 10

            Icon {
                anchors.verticalCenter: parent.verticalCenter
                name: "search"
                size: 20
                color: Theme.textMuted
            }

            Txt {
                id: query
                anchors.verticalCenter: parent.verticalCenter
                visible: root.filter !== ""
                text: root.filter
                font.pixelSize: Theme.fontBody + 1
            }

            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: 2
                height: 20
                color: Theme.accentInk

                SequentialAnimation on opacity {
                    loops: Animation.Infinite
                    NumberAnimation { to: 0; duration: 530; easing.type: Easing.InOutQuad }
                    NumberAnimation { to: 1; duration: 530; easing.type: Easing.InOutQuad }
                }
            }

            Txt {
                anchors.verticalCenter: parent.verticalCenter
                visible: root.filter === ""
                text: "Type to filter"
                color: Theme.textFaint
                font.pixelSize: Theme.fontBody + 1
            }
        }
    }

    Item {
        id: hud

        readonly property real lean: strip.shear * (y + height / 2 - strip.middle)

        x: strip.heroLeft + lean
        y: strip.middle + strip.heroHeight / 2 + 26
        width: strip.heroWidth
        height: title.implicitHeight + facts.implicitHeight + 4
        visible: root.entry !== null

        Txt {
            id: title
            anchors { left: parent.left; right: tally.left; rightMargin: 24 }
            text: root.entry?.title ?? ""
            font.family: Theme.displayFamily
            font.pixelSize: 34
            font.weight: Theme.look.displayWeight
        }

        Row {
            id: facts
            anchors { left: parent.left; top: title.bottom; topMargin: 4 }
            spacing: 14

            Readout {
                visible: root.size !== null
                text: root.size ? `${root.size.width} × ${root.size.height}` : ""
                color: Theme.textMuted
                horizontalAlignment: Text.AlignLeft
                font.weight: Font.Medium
            }

            Txt {
                text: root.entry?.path === "" ? `${Theme.look.name} look` : root.extension
                color: Theme.textFaint
                font.pixelSize: Theme.fontSmall + 1
                font.weight: Font.Medium
            }
        }

        Readout {
            id: tally
            anchors { right: parent.right; verticalCenter: title.verticalCenter }
            text: `${strip.current + 1} of ${root.entries.length}`
            color: Theme.accentInk
            font.pixelSize: Theme.fontTitle
            font.weight: Font.Bold
        }
    }

    Column {
        anchors.horizontalCenter: parent.horizontalCenter
        y: hud.y + (hud.visible ? hud.height + 28 : 0)
        visible: root.library.length === 0 || (root.searching && root.entries.length === 0)
        spacing: 12

        Txt {
            anchors.horizontalCenter: parent.horizontalCenter
            text: root.library.length === 0 ? "Drop images into Pictures/Wallpapers to see them here" : `Nothing matches “${root.filter}”`
            color: Theme.textMuted
        }

        Chip {
            anchors.horizontalCenter: parent.horizontalCenter
            visible: root.library.length === 0
            icon: "folder_open"
            label: "Open folder"
            onClicked: {
                Quickshell.execDetached(["sh", "-c", `mkdir -p "$1" && exec uwsm app -- xdg-open "$1"`, "sh", Wallpapers.directory]);
                Shell.active = "";
            }
        }
    }

    Row {
        anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 30 }
        spacing: 26

        Repeater {
            model: [
                { keys: [{ icons: ["arrow_back"] }, { icons: ["arrow_forward"] }], label: "Browse" },
                { keys: [{ icons: ["keyboard_return"] }], label: "Set desktop" },
                { keys: [{ label: "Shift" }, { icons: ["keyboard_return"] }], label: "Set lock screen" },
                { keys: [{ label: "R" }], label: "Shuffle" },
                { keys: [{ label: "/" }], label: "Filter" },
                { keys: [{ label: "Esc" }], label: root.searching ? "Clear filter" : "Cancel" }
            ]

            Row {
                id: hint

                required property var modelData

                spacing: 8

                Row {
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 3

                    Repeater {
                        model: hint.modelData.keys

                        Keycap {
                            required property var modelData
                            label: modelData.label ?? ""
                            icons: modelData.icons ?? []
                        }
                    }
                }

                Txt {
                    anchors.verticalCenter: parent.verticalCenter
                    text: hint.modelData.label
                    color: Theme.textMuted
                    font.pixelSize: Theme.fontSmall + 1
                }
            }
        }
    }
}
