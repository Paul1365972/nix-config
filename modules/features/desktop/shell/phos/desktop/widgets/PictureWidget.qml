pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Qt.labs.folderlistmodel
import Quickshell
import Quickshell.Widgets
import qs.theme
import qs.services
import qs.components
import ".."
import "../../services/Paths.js" as Paths

Item {
    id: root

    required property WidgetHost host

    readonly property string face: host.face
    readonly property var options: host.options
    readonly property var longSides: ({ small: 220, medium: 300, large: 400 })
    readonly property var shapes: ({ landscape: Qt.size(1, 0.75), portrait: Qt.size(0.75, 1), square: Qt.size(0.85, 0.85) })
    readonly property int mat: Math.max(2, Theme.borderWidth)
    readonly property var frames: ({
        plain: { pad: 6, foot: 6, tilt: 0, corner: Math.max(Theme.radius, 12) - 6 },
        polaroid: { pad: 10, foot: options.caption ? 40 : 10, tilt: -2, corner: 2, sheet: paper, sheetCorner: 3 },
        tape: { pad: mat, foot: mat, tilt: 1.5, corner: Math.max(0, Theme.radiusSmall - mat), sheet: Theme.frame, sheetCorner: Theme.radiusSmall }
    })
    readonly property var frame: frames[face]
    readonly property real pictureWidth: Math.round(longSides[options.size] * shapes[options.shape].width)
    readonly property real pictureHeight: Math.round(longSides[options.size] * shapes[options.shape].height)
    readonly property color paper: Theme.light ? Theme.surface : Theme.text
    readonly property color paperInk: Theme.light ? Theme.text : Theme.background

    readonly property bool cycling: Picture.source !== "" && (options.slideshow || !Picture.single)
    readonly property var files: lister.object
    readonly property int fileCount: files?.count ?? 0
    readonly property int origin: Picture.single && fileCount > 0 ? Math.max(0, files.indexOf(Paths.toUrl(Picture.source))) : 0
    property int steps: 0
    readonly property string shown: !cycling ? Picture.source : fileCount > 0 ? files.get((origin + steps) % fileCount, "filePath") : ""
    readonly property real pixelRatio: QsWindow.window?.devicePixelRatio ?? 1

    implicitWidth: pictureWidth + frame.pad * 2
    implicitHeight: pictureHeight + frame.pad + frame.foot

    Connections {
        target: Picture
        function onSourceChanged(): void { root.steps = 0; }
    }

    Instantiator {
        id: lister
        active: root.cycling

        FolderListModel {
            folder: Paths.toUrl(Picture.folder)
            nameFilters: Picture.nameFilters
            caseSensitive: false
            showDirs: false
            sortField: FolderListModel.Name
        }
    }

    Timer {
        interval: root.options.minutes * 60000
        running: root.cycling && root.fileCount > 1
        repeat: true
        onTriggered: root.steps++
    }

    Item {
        anchors.fill: parent
        rotation: root.frame.tilt
        antialiasing: true

        WidgetCard {
            host: root.host
            visible: root.face === "plain"
            anchors.fill: parent
        }

        Rectangle {
            visible: root.face !== "plain" && Theme.hardShadow > 0
            x: Theme.hardShadow
            y: Theme.hardShadow
            width: parent.width
            height: parent.height
            radius: root.frame.sheetCorner ?? 0
            color: Theme.shadowColor
            antialiasing: true
        }

        Rectangle {
            visible: root.face !== "plain"
            anchors.fill: parent
            radius: root.frame.sheetCorner ?? 0
            color: root.frame.sheet ?? "transparent"
            border.width: root.face === "polaroid" ? Math.max(1, Theme.borderWidth) : 0
            border.color: Theme.borderWidth > 1 ? Theme.frame : Theme.outline
            antialiasing: true
        }

        ClippingRectangle {
            id: box
            x: root.frame.pad
            y: root.frame.pad
            width: root.pictureWidth
            height: root.pictureHeight
            radius: root.frame.corner
            color: Theme.surfaceHigh
            antialiasing: true

            Image {
                id: image
                anchors.fill: parent
                source: root.shown === "" ? "" : Paths.toUrl(root.shown)
                sourceSize: Qt.size(Math.round(box.width * root.pixelRatio), Math.round(box.height * root.pixelRatio))
                fillMode: root.options.fit === "crop" ? Image.PreserveAspectCrop : Image.PreserveAspectFit
                asynchronous: true
                autoTransform: true
                opacity: status === Image.Ready ? 1 : 0

                Behavior on opacity { NumberAnimation { duration: Theme.durationSlow; easing.type: Easing.OutCubic } }
            }

            ColumnLayout {
                visible: image.status !== Image.Ready && image.status !== Image.Loading
                anchors.centerIn: parent
                width: parent.width - 32
                spacing: 6

                Icon {
                    Layout.alignment: Qt.AlignHCenter
                    name: image.status === Image.Error ? "broken_image" : "add_photo_alternate"
                    size: 34
                    color: Theme.textFaint
                }

                Txt {
                    Layout.fillWidth: true
                    horizontalAlignment: Text.AlignHCenter
                    wrapMode: Text.WordWrap
                    maximumLineCount: 2
                    text: image.status === Image.Error ? "This picture does not load" : root.cycling ? "No pictures in this folder" : "Drop a picture or a folder here"
                    color: Theme.textMuted
                    font.pixelSize: Theme.fontSmall
                    font.weight: Font.DemiBold
                }
            }

            Rectangle {
                anchors.fill: parent
                visible: catcher.containsDrag
                color: Qt.alpha(Theme.accent, 0.3)
                border.width: 2
                border.color: Theme.accent
                radius: box.radius
            }
        }

        Txt {
            visible: root.face === "polaroid" && root.options.caption
            anchors { left: parent.left; right: parent.right; bottom: parent.bottom; leftMargin: 12; rightMargin: 12 }
            height: root.frame.foot
            horizontalAlignment: Text.AlignHCenter
            text: Paths.name(root.shown).replace(/\.[^.]+$/, "")
            color: root.paperInk
            font.family: Theme.displayFamily
            font.pixelSize: Theme.fontBody
            font.weight: Font.DemiBold
        }

        Repeater {
            model: root.face === "tape" ? [{ side: 0, tint: Theme.accent }, { side: 1, tint: Theme.secondary }] : []

            Rectangle {
                required property var modelData

                x: modelData.side === 0 ? -22 : parent.width - width + 22
                y: -2
                width: 76
                height: 22
                rotation: modelData.side === 0 ? -38 : 38
                color: Qt.alpha(modelData.tint, 0.78)
                border.width: Theme.borderWidth > 1 ? 1.5 : 0
                border.color: Theme.frame
                antialiasing: true
            }
        }
    }

    MouseArea {
        id: pointer
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: {
            if (root.shown === "")
                Picture.choose(false);
            else if (root.cycling)
                root.steps++;
        }
        onDoubleClicked: {
            if (root.shown !== "")
                Quickshell.execDetached(["xdg-open", root.shown]);
        }

        Row {
            anchors { right: parent.right; bottom: parent.bottom; rightMargin: root.frame.pad + 8; bottomMargin: root.frame.foot + 8 }
            spacing: 4
            opacity: pointer.containsMouse ? 1 : 0

            Behavior on opacity { NumberAnimation { duration: Theme.durationFast; easing.type: Easing.OutCubic } }

            Repeater {
                model: [
                    { icon: "image", run: () => Picture.choose(false) },
                    { icon: "folder_open", run: () => Picture.choose(true) }
                ]

                IconButton {
                    required property var modelData

                    implicitWidth: 28
                    implicitHeight: 28
                    restColor: Theme.barSurface
                    showBorder: Theme.borderWidth > 1
                    icon: modelData.icon
                    iconSize: 16
                    iconColor: Theme.barText
                    onClicked: modelData.run()
                }
            }
        }
    }

    DropArea {
        id: catcher
        anchors.fill: parent
        keys: ["text/uri-list"]
        onDropped: drop => {
            if (!drop.hasUrls)
                return;
            Picture.show(drop.urls[0]);
            drop.accept(Qt.CopyAction);
        }
    }
}
