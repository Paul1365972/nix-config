pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets
import qs.theme
import qs.services
import qs.components

Overlay {
    id: root
    name: "style"

    Item {
        focus: true
        Keys.onLeftPressed: Theme.cycle(-1)
        Keys.onRightPressed: Theme.cycle(1)
    }

    Card {
        id: sheet
        anchors.centerIn: parent
        width: Math.min(1160, parent.width - 96)
        height: column.implicitHeight + 48

        property real reveal: 0
        opacity: reveal
        scale: 0.95 + 0.05 * reveal

        Component.onCompleted: revealAnim.start()

        NumberAnimation {
            id: revealAnim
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
            anchors.fill: parent
            anchors.margins: 24
            spacing: 16

            RowLayout {
                Layout.fillWidth: true
                spacing: 10

                Txt { Layout.fillWidth: true; text: "Style & Wallpapers"; font.pixelSize: Theme.fontHeadline; font.weight: Font.DemiBold }

                Clickable {
                    visible: Theme.rice.key === "tsuki"
                    implicitWidth: variantRow.implicitWidth + 22
                    implicitHeight: 32
                    restColor: Theme.surfaceHigh
                    highlighted: Settings.tsukiParchment
                    onClicked: Settings.tsukiParchment = !Settings.tsukiParchment

                    RowLayout {
                        id: variantRow
                        anchors.centerIn: parent
                        spacing: 6

                        Icon {
                            name: Settings.tsukiParchment ? "light_mode" : "dark_mode"
                            size: 16
                            color: Settings.tsukiParchment ? Theme.accentText : Theme.textMuted
                        }

                        Txt {
                            text: Settings.tsukiParchment ? "YoRHa Parchment" : "Tsuki Noir"
                            font.pixelSize: Theme.fontSmall + 1
                            color: Settings.tsukiParchment ? Theme.accentText : Theme.text
                        }
                    }
                }

                IconButton { icon: "close"; onClicked: Shell.active = "" }
            }

            Section { text: "Rice" }

            RowLayout {
                Layout.fillWidth: true
                spacing: 10

                Repeater {
                    model: Theme.rices

                    RiceTile {
                        id: tile
                        required property var modelData
                        readonly property real ratio: width / 1600

                        Layout.fillWidth: true
                        implicitHeight: width * 0.56 + 44
                        selected: modelData.key === Theme.rice.key
                        label: modelData.name
                        caption: modelData.mood
                        onClicked: Settings.rice = modelData.key

                        Backdrop { anchors.fill: parent; rice: tile.modelData }

                        Rectangle {
                            visible: tile.modelData.barLayout === "capsule"
                            anchors.horizontalCenter: parent.horizontalCenter
                            y: 7
                            width: parent.width * 0.68
                            height: 10
                            radius: 5
                            color: tile.modelData.background
                            border.width: 1
                            border.color: tile.modelData.frame
                        }

                        Row {
                            visible: tile.modelData.barLayout === "comic"
                            anchors { left: parent.left; right: parent.right; top: parent.top; margins: 6 }
                            spacing: 6

                            Rectangle {
                                width: parent.width * 0.38
                                height: 10
                                radius: 4
                                color: tile.modelData.barSurface
                                border.width: 1
                                border.color: tile.modelData.frame
                            }

                            Rectangle {
                                width: parent.width * 0.24
                                height: 10
                                radius: 4
                                color: tile.modelData.bannerSecondary
                                border.width: 1
                                border.color: tile.modelData.frame
                            }

                            Rectangle {
                                width: parent.width * 0.30
                                height: 10
                                radius: 4
                                color: tile.modelData.barSurface
                                border.width: 1
                                border.color: tile.modelData.frame
                            }
                        }

                        Item {
                            visible: tile.modelData.barLayout === "left-rail"
                            anchors.fill: parent

                            Rectangle {
                                x: 5
                                y: 6
                                width: 10
                                height: parent.height - 12
                                radius: 5
                                color: tile.modelData.barSurface
                                border.width: 1
                                border.color: tile.modelData.frame
                            }

                            Rectangle {
                                x: parent.width - 13
                                anchors.verticalCenter: parent.verticalCenter
                                width: 8
                                height: parent.height * 0.56
                                radius: 4
                                color: tile.modelData.barSurface
                                border.width: 1
                                border.color: tile.modelData.frame
                            }
                        }

                        Rectangle {
                            visible: tile.modelData.barLayout === "bottom-dock" || tile.modelData.barLayout === "tactical"
                            readonly property real inset: tile.modelData.barFloating ? 6 : 0

                            x: inset
                            y: parent.height - height - inset
                            width: parent.width - inset * 2
                            height: tile.modelData.barFloating ? 10 : 8
                            radius: tile.modelData.pills ? height / 2 : 0
                            color: tile.modelData.barSurface !== "" ? tile.modelData.barSurface : tile.modelData.background
                            border.width: 1
                            border.color: tile.modelData.frame
                        }

                        Repeater {
                            model: 2

                            Rectangle {
                                required property int index
                                readonly property real gap: tile.modelData.gapsOut * tile.ratio * 2.2

                                x: parent.width * (0.12 + index * 0.39) + gap / 2
                                y: tile.modelData.barBottom ? parent.height * 0.16 : parent.height * 0.28
                                width: parent.width * 0.36 - gap
                                height: parent.height * 0.48
                                radius: tile.modelData.rounding * tile.ratio * 2.2
                                color: tile.modelData.surface
                                border.width: tile.modelData.borderWidth > 0 ? 1.5 : 0
                                border.color: index === 0 ? tile.modelData.accent : tile.modelData.frame

                                Text {
                                    anchors { left: parent.left; top: parent.top; margins: 8 }
                                    text: "Aa"
                                    color: index === 0 ? tile.modelData.accentInk : tile.modelData.text
                                    font.family: index === 0 ? tile.modelData.displayFont : tile.modelData.font
                                    font.pixelSize: 18
                                    font.weight: Font.DemiBold
                                }
                            }
                        }
                    }
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                Section { Layout.fillWidth: true; text: `Wallpaper for ${Theme.rice.name}` }

                RowLayout {
                    spacing: 4

                    Repeater {
                        model: [
                            { key: "auto", label: "Auto FX" },
                            { key: "contagion", label: "Contagion" },
                            { key: "scan", label: "Diagonal Scan" }
                        ]

                        Clickable {
                            id: modeChip
                            required property var modelData

                            implicitWidth: modeLabel.implicitWidth + 18
                            implicitHeight: 30
                            restColor: Theme.surfaceHigh
                            highlighted: Settings.wallpaperTransition === modelData.key
                            onClicked: Settings.wallpaperTransition = modelData.key

                            Txt {
                                id: modeLabel
                                anchors.centerIn: parent
                                text: modeChip.modelData.label
                                font.pixelSize: Theme.fontSmall
                                font.weight: modeChip.highlighted ? Font.DemiBold : Font.Normal
                                color: modeChip.highlighted ? Theme.accentText : Theme.text
                            }
                        }
                    }
                }

                Clickable {
                    id: accentToggle
                    enabled: Wallpapers.usingImage
                    opacity: enabled ? 1 : 0.4
                    implicitWidth: accentChip.implicitWidth + 22
                    implicitHeight: 30
                    restColor: Theme.surfaceHigh
                    highlighted: enabled && Settings.accentFromWallpaper
                    onClicked: Settings.accentFromWallpaper = !Settings.accentFromWallpaper

                    RowLayout {
                        id: accentChip
                        anchors.centerIn: parent
                        spacing: 6

                        Icon {
                            name: "colorize"
                            size: 15
                            color: accentToggle.highlighted ? Theme.accentText : Theme.textMuted
                        }

                        Txt {
                            text: "Accent from wallpaper"
                            font.pixelSize: Theme.fontSmall
                            color: accentToggle.highlighted ? Theme.accentText : Theme.text
                        }
                    }
                }
            }

            Flickable {
                Layout.fillWidth: true
                Layout.preferredHeight: 176
                contentWidth: ribbonRow.implicitWidth + 64
                contentHeight: 176
                clip: true
                boundsBehavior: Flickable.StopAtBounds

                Row {
                    id: ribbonRow
                    x: 32
                    y: 10
                    spacing: 12

                    RibbonCard {
                        selected: !Wallpapers.usingImage
                        label: "Drawn"
                        onClicked: Settings.setWallpaper("")

                        Backdrop { anchors.fill: parent }
                    }

                    Repeater {
                        model: Wallpapers.files

                        RibbonCard {
                            id: wallpaperCard
                            required property string filePath
                            required property string fileName

                            selected: Wallpapers.path === filePath
                            label: fileName
                            onClicked: Settings.setWallpaper(filePath)

                            Image {
                                anchors.fill: parent
                                source: `file://${wallpaperCard.filePath}`
                                sourceSize.width: 380
                                sourceSize.height: 240
                                fillMode: Image.PreserveAspectCrop
                                asynchronous: true
                            }
                        }
                    }

                    RibbonCard {
                        label: "Add your own"
                        onClicked: Quickshell.execDetached(["sh", "-c", `mkdir -p "$1" && exec uwsm app -- xdg-open "$1"`, "sh", Wallpapers.directory])

                        Rectangle {
                            anchors.fill: parent
                            color: Theme.surfaceHigh
                            Icon { anchors.centerIn: parent; name: "add_photo_alternate"; size: 34; color: Theme.textMuted }
                        }
                    }
                }
            }
        }
    }

    component Section: Txt {
        font.pixelSize: Theme.fontSmall + 1
        font.weight: Font.DemiBold
        font.letterSpacing: 0.6
        color: Theme.textMuted
    }

    component RiceTile: Clickable {
        id: tile
        property bool selected: false
        property string label
        property string caption
        default property alias preview: frame.data

        radius: Theme.radius

        ClippingRectangle {
            id: frame
            anchors { fill: parent; bottomMargin: 44 }
            radius: Theme.radius
            color: "transparent"
            border.width: tile.selected ? 3 : 1
            border.color: tile.selected ? Theme.accent : Theme.outline
        }

        Column {
            anchors { left: parent.left; right: parent.right; bottom: parent.bottom }

            Txt {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                text: tile.label
                color: tile.selected ? Theme.text : Theme.textMuted
                font.pixelSize: Theme.fontBody
                font.weight: Font.DemiBold
            }

            Txt {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                text: tile.caption
                color: Theme.textFaint
                font.pixelSize: Theme.fontSmall - 1
            }
        }
    }

    component RibbonCard: MouseArea {
        id: card
        property bool selected: false
        property string label
        default property alias art: contentHolder.data

        readonly property real skewFactor: Math.tan((Theme.rice.ribbonSkew ?? -14) * Math.PI / 180)
        readonly property real halfShift: skewFactor * height / 2

        width: selected ? 250 : containsMouse ? 170 : 108
        height: 154
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor

        Behavior on width { NumberAnimation { duration: Theme.duration; easing.type: Easing.OutCubic } }

        ClippingRectangle {
            anchors.fill: parent
            radius: Math.min(12, Theme.radius)
            color: Theme.surfaceHigh
            border.width: card.selected ? 3 : 1.5
            border.color: card.selected ? Theme.accent : Theme.frame

            transform: Matrix4x4 {
                matrix: Qt.matrix4x4(
                    1, card.skewFactor, 0, -card.halfShift,
                    0, 1, 0, 0,
                    0, 0, 1, 0,
                    0, 0, 0, 1
                )
            }

            Item {
                id: contentHolder
                anchors { fill: parent; leftMargin: -28; rightMargin: -28 }

                transform: Matrix4x4 {
                    matrix: Qt.matrix4x4(
                        1, -card.skewFactor, 0, card.halfShift,
                        0, 1, 0, 0,
                        0, 0, 1, 0,
                        0, 0, 0, 1
                    )
                }
            }

            Rectangle {
                anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
                height: 32
                opacity: card.selected || card.containsMouse ? 1 : 0
                color: Qt.alpha("#000000", 0.62)
                Behavior on opacity { NumberAnimation { duration: Theme.durationFast } }

                Txt {
                    anchors { fill: parent; leftMargin: 14; rightMargin: 14 }
                    verticalAlignment: Text.AlignVCenter
                    text: card.label
                    color: "#ffffff"
                    font.pixelSize: Theme.fontSmall
                    font.weight: Font.DemiBold

                    transform: Matrix4x4 {
                        matrix: Qt.matrix4x4(
                            1, -card.skewFactor, 0, card.skewFactor * 16,
                            0, 1, 0, 0,
                            0, 0, 1, 0,
                            0, 0, 0, 1
                        )
                    }
                }
            }
        }
    }
}
