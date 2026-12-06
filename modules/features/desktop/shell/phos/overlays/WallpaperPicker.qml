pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.theme
import qs.services
import qs.components

Overlay {
    id: root

    property string target: "desktop"
    property string sortMode: "name"
    property bool positioned: false

    readonly property bool forLock: target === "lock"
    readonly property string appliedPath: forLock ? Wallpapers.lockPath : Wallpapers.path
    readonly property var sortLabels: ({ name: "Name A–Z", reverse: "Name Z–A", newest: "Newest first" })
    readonly property var library: {
        const list = [];
        for (let index = 0; index < Wallpapers.files.count; index++) {
            list.push({
                path: Wallpapers.files.get(index, "filePath"),
                name: Wallpapers.files.get(index, "fileName"),
                modified: Wallpapers.files.get(index, "fileModified")
            });
        }
        return list;
    }
    readonly property var entries: {
        const needle = search.text.trim().toLowerCase();
        const list = library.filter(entry => needle === "" || entry.name.toLowerCase().includes(needle));
        if (sortMode === "newest")
            return list.sort((first, second) => second.modified - first.modified);
        list.sort((first, second) => first.name.localeCompare(second.name));
        return sortMode === "reverse" ? list.reverse() : list;
    }

    function apply(path: string): void {
        if (forLock)
            Settings.setLockWallpaper(path);
        else
            Settings.setWallpaper(path);
    }

    function applyCurrent(): void {
        if (wheel.currentEntry)
            apply(wheel.currentEntry.path);
    }

    function cycleSort(): void {
        sortMode = sortMode === "name" ? "reverse" : sortMode === "reverse" ? "newest" : "name";
    }

    function shuffle(): void {
        if (entries.length < 2)
            return;
        let index = wheel.currentIndex;
        while (index === wheel.currentIndex)
            index = Math.floor(Math.random() * entries.length);
        wheel.currentIndex = index;
    }

    function openFolder(): void {
        Quickshell.execDetached(["sh", "-c", `mkdir -p "$1" && exec uwsm app -- xdg-open "$1"`, "sh", Wallpapers.directory]);
        Shell.active = "";
    }

    function positionOnce(): void {
        if (positioned || entries.length === 0)
            return;
        positioned = true;
        wheel.focusPath(appliedPath);
    }

    name: "wallpapers"
    onEntriesChanged: Qt.callLater(root.positionOnce)
    Component.onCompleted: Qt.callLater(root.positionOnce)

    Card {
        id: sheet

        property real reveal: 0

        anchors.centerIn: parent
        width: Math.min(1240, parent.width - 96)
        height: column.implicitHeight + 48
        opacity: reveal
        scale: 0.95 + 0.05 * reveal

        Component.onCompleted: revealAnimation.start()

        NumberAnimation {
            id: revealAnimation
            target: sheet
            property: "reveal"
            from: 0
            to: 1
            duration: Theme.rice.motion === "snap" ? 130 : 210
            easing.type: Theme.rice.motion === "spring" ? Easing.OutBack : Easing.OutCubic
            easing.overshoot: 0.75
        }

        MouseArea { anchors.fill: parent }

        ColumnLayout {
            id: column
            anchors { fill: parent; margins: 24 }
            spacing: 14

            RowLayout {
                Layout.fillWidth: true
                spacing: 10

                Txt {
                    text: "Wallpapers"
                    font.pixelSize: Theme.fontHeadline
                    font.weight: Font.DemiBold
                }

                Txt {
                    Layout.fillWidth: true
                    Layout.alignment: Qt.AlignBottom
                    Layout.bottomMargin: 4
                    text: `for ${Theme.rice.name}`
                    color: Theme.textMuted
                }

                Segmented {
                    Layout.preferredWidth: 280
                    Layout.preferredHeight: 36
                    options: [
                        { key: "desktop", label: "Desktop", icon: "desktop_windows" },
                        { key: "lock", label: "Lockscreen", icon: "lock" }
                    ]
                    currentKey: root.target
                    onSelected: key => {
                        root.target = key;
                        wheel.focusPath(root.appliedPath);
                    }
                }

                IconButton {
                    icon: "close"
                    onClicked: Shell.active = ""
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                Field {
                    id: search
                    Layout.preferredWidth: 300
                    implicitHeight: 38
                    icon: "search"
                    placeholder: "Filter wallpapers"
                    onAccepted: root.applyCurrent()
                    input.Keys.onPressed: event => {
                        const idle = search.text === "";
                        if (event.key === Qt.Key_Down || event.key === Qt.Key_Tab || (idle && event.key === Qt.Key_Right))
                            wheel.incrementCurrentIndex();
                        else if (event.key === Qt.Key_Up || event.key === Qt.Key_Backtab || (idle && event.key === Qt.Key_Left))
                            wheel.decrementCurrentIndex();
                        else
                            return;
                        event.accepted = true;
                    }
                }

                Chip {
                    icon: "sort"
                    label: root.sortLabels[root.sortMode]
                    onClicked: root.cycleSort()
                }

                Chip {
                    icon: "shuffle"
                    label: "Shuffle"
                    enabled: root.entries.length > 1
                    onClicked: root.shuffle()
                }

                Item { Layout.fillWidth: true }

                Txt {
                    text: "Transition"
                    color: Theme.textFaint
                    font.pixelSize: Theme.fontSmall
                }

                Repeater {
                    model: [
                        { key: "auto", label: "Auto" },
                        { key: "contagion", label: "Contagion" },
                        { key: "scan", label: "Scan" }
                    ]

                    Chip {
                        required property var modelData

                        label: modelData.label
                        highlighted: Settings.wallpaperTransition === modelData.key
                        onClicked: Settings.wallpaperTransition = modelData.key
                    }
                }
            }

            Item {
                Layout.fillWidth: true
                Layout.preferredHeight: wheel.implicitHeight

                WallpaperWheel {
                    id: wheel
                    anchors.fill: parent
                    entries: root.entries
                    selectedPath: root.appliedPath
                    onChosen: path => root.apply(path)
                }

                Column {
                    visible: root.entries.length === 0
                    anchors.centerIn: parent
                    spacing: 8

                    Icon {
                        anchors.horizontalCenter: parent.horizontalCenter
                        name: "image_search"
                        size: 40
                        color: Theme.textFaint
                    }

                    Txt {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: root.library.length === 0 ? "No wallpapers yet, drop images into the folder" : "Nothing matches that filter"
                        color: Theme.textMuted
                    }
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 0

                    Txt {
                        Layout.fillWidth: true
                        text: wheel.currentEntry?.name ?? ""
                        font.weight: Font.Bold
                    }

                    Txt {
                        Layout.fillWidth: true
                        text: root.entries.length > 0 ? `${wheel.currentIndex + 1} of ${root.entries.length}` : ""
                        color: Theme.textFaint
                        font.pixelSize: Theme.fontSmall
                    }
                }

                Chip {
                    icon: "folder_open"
                    label: "Open Folder"
                    implicitHeight: 40
                    onClicked: root.openFolder()
                }

                Chip {
                    icon: root.forLock ? "link" : "brush"
                    label: root.forLock ? "Follow Desktop" : "Drawn Backdrop"
                    implicitHeight: 40
                    highlighted: root.appliedPath === ""
                    onClicked: root.apply("")
                }

                Chip {
                    icon: root.forLock ? "lock" : "wallpaper"
                    label: root.forLock ? "Set as Lockscreen" : "Set as Desktop"
                    implicitHeight: 40
                    enabled: wheel.currentEntry !== null && wheel.currentEntry.path !== root.appliedPath
                    highlighted: enabled
                    tactileShadow: Theme.hardShadow > 0
                    onClicked: root.applyCurrent()
                }
            }
        }
    }

    component Chip: Clickable {
        id: chip

        property string icon
        property string label
        readonly property color ink: highlighted ? Theme.accentText : Theme.text

        implicitWidth: chipRow.implicitWidth + 24
        implicitHeight: 34
        opacity: enabled ? 1 : 0.45
        restColor: Theme.surfaceHigh
        showBorder: Theme.borderWidth > 1

        Row {
            id: chipRow
            anchors.centerIn: parent
            spacing: 6

            Icon {
                visible: chip.icon !== ""
                anchors.verticalCenter: parent.verticalCenter
                name: chip.icon
                size: 16
                color: chip.ink
            }

            Txt {
                anchors.verticalCenter: parent.verticalCenter
                text: chip.label
                color: chip.ink
                font.pixelSize: Theme.fontSmall
                font.weight: Font.DemiBold
            }
        }
    }
}
