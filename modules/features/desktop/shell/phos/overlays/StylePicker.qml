pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell.Widgets
import qs.theme
import qs.services
import qs.components

Overlay {
    id: root

    readonly property string activeKey: Theme.pendingRice !== "" ? Theme.pendingRice : Theme.rice.key

    name: "style"

    Item {
        focus: true
        Keys.onLeftPressed: Theme.cycle(-1)
        Keys.onRightPressed: Theme.cycle(1)
    }

    Card {
        id: sheet
        property real reveal: 0

        anchors.centerIn: parent
        width: Math.min(1160, parent.width - 96)
        height: column.implicitHeight + 48
        opacity: reveal
        scale: 0.95 + 0.05 * reveal

        NumberAnimation {
            running: true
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
            spacing: 16

            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                Txt { Layout.fillWidth: true; text: "Style"; font.pixelSize: Theme.fontHeadline; font.weight: Font.DemiBold }

                Chip {
                    visible: Theme.rice.key === "tsuki"
                    icon: Settings.tsukiParchment ? "light_mode" : "dark_mode"
                    label: Settings.tsukiParchment ? "YoRHa Parchment" : "Tsuki Noir"
                    highlighted: Settings.tsukiParchment
                    onClicked: Settings.tsukiParchment = !Settings.tsukiParchment
                }

                Chip { icon: "dashboard_customize"; label: "Edit Desktop"; onClicked: Shell.openEdit(root.screen, "widgets") }
                Chip { icon: "wallpaper"; label: "Wallpaper Wheel"; onClicked: Shell.toggle("wallpapers", root.screen) }
                IconButton { icon: "close"; onClicked: Shell.active = "" }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 10

                Repeater {
                    model: Theme.rices

                    Clickable {
                        id: tile
                        required property var modelData
                        readonly property var palette: Theme.resolveRice(modelData.key)
                        readonly property bool current: modelData.key === root.activeKey
                        readonly property real inset: palette.barFloating ? 6 : 0

                        Layout.fillWidth: true
                        implicitHeight: width * 0.56 + 44
                        radius: Theme.radius
                        onClicked: Theme.switchTo(modelData.key)

                        ClippingRectangle {
                            anchors { fill: parent; bottomMargin: 44 }
                            radius: Theme.radius
                            color: tile.palette.background
                            border.width: tile.current ? 3 : 1
                            border.color: tile.current ? Theme.accent : Theme.outline

                            Backdrop { anchors.fill: parent; rice: tile.palette }

                            Rectangle {
                                x: (parent.width - width) / 2
                                y: tile.palette.barBottom ? parent.height - height - tile.inset : tile.inset
                                width: tile.palette.barShell === "console" ? parent.width * 0.62 : parent.width - tile.inset * 2
                                height: 9
                                radius: tile.palette.pills ? height / 2 : 0
                                color: tile.palette.barSurface !== "" ? tile.palette.barSurface : tile.palette.background
                                border.width: 1
                                border.color: tile.palette.barFrame !== "" ? tile.palette.barFrame : tile.palette.frame
                            }

                            Rectangle {
                                x: parent.width * 0.14
                                y: parent.height * (tile.palette.barBottom ? 0.16 : 0.3)
                                width: parent.width * 0.72
                                height: parent.height * 0.5
                                radius: tile.palette.rounding * 0.4
                                color: tile.palette.surface
                                border.width: 1.5
                                border.color: tile.palette.accent

                                Text {
                                    anchors { left: parent.left; top: parent.top; margins: 8 }
                                    text: "Aa"
                                    color: tile.palette.accentInk
                                    font.family: tile.palette.displayFont
                                    font.pixelSize: 18
                                    font.weight: Font.DemiBold
                                }
                            }
                        }

                        Column {
                            anchors { left: parent.left; right: parent.right; bottom: parent.bottom }

                            Txt {
                                width: parent.width
                                horizontalAlignment: Text.AlignHCenter
                                text: tile.modelData.name
                                color: tile.current ? Theme.text : Theme.textMuted
                                font.weight: Font.DemiBold
                            }

                            Txt {
                                width: parent.width
                                horizontalAlignment: Text.AlignHCenter
                                text: tile.modelData.mood
                                color: Theme.textFaint
                                font.pixelSize: Theme.fontSmall - 1
                            }
                        }
                    }
                }
            }

            RowLayout {
                visible: Theme.rice.key === "sekaipop"
                Layout.fillWidth: true
                spacing: 8

                Txt { text: "GROUP"; color: Theme.textMuted; font.pixelSize: 11; font.weight: Font.ExtraBold; font.letterSpacing: 1.3 }

                Repeater {
                    model: Theme.sekaiGroups

                    Chip {
                        id: swatch
                        required property var modelData

                        label: modelData.shortName
                        highlighted: modelData.key === Settings.sekaiGroup
                        onClicked: Settings.sekaiGroup = modelData.key

                        Rectangle {
                            x: 9
                            anchors.verticalCenter: parent.verticalCenter
                            width: 15
                            height: 15
                            radius: 7.5
                            color: swatch.modelData.a
                            border.width: 3
                            border.color: swatch.modelData.b
                        }
                    }
                }

                Item { Layout.fillWidth: true }

                Chip {
                    icon: Settings.sekaiDark ? "dark_mode" : "light_mode"
                    label: Settings.sekaiDark ? "Dark" : "Light"
                    highlighted: Settings.sekaiDark
                    onClicked: Settings.sekaiDark = !Settings.sekaiDark
                }
            }

            SectionTag { Layout.fillWidth: true; text: `Wallpaper for ${Theme.rice.name}` }

            Flickable {
                id: ribbon
                Layout.fillWidth: true
                Layout.preferredHeight: 176
                contentWidth: ribbonRow.implicitWidth + 64
                clip: true
                boundsBehavior: Flickable.StopAtBounds

                WheelHandler {
                    onWheel: event => {
                        const delta = event.angleDelta.y !== 0 ? event.angleDelta.y : event.angleDelta.x;
                        ribbon.contentX = Math.max(0, Math.min(Math.max(0, ribbon.contentWidth - ribbon.width), ribbon.contentX - delta));
                    }
                }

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
                                sourceSize: Qt.size(380, 240)
                                fillMode: Image.PreserveAspectCrop
                                asynchronous: true
                            }
                        }
                    }
                }
            }
        }
    }

    component Chip: Clickable {
        id: chip
        property string icon
        property string label
        readonly property color ink: highlighted ? Theme.accentText : Theme.text

        implicitWidth: chipLabel.implicitWidth + 42
        implicitHeight: 32
        restColor: Theme.surfaceHigh
        showBorder: Theme.borderWidth > 1

        Icon { x: 9; anchors.verticalCenter: parent.verticalCenter; name: chip.icon; size: 15; color: chip.ink }

        Txt {
            id: chipLabel
            x: 30
            anchors.verticalCenter: parent.verticalCenter
            text: chip.label
            color: chip.ink
            font.pixelSize: Theme.fontSmall
            font.weight: Font.DemiBold
        }
    }

    component RibbonCard: MouseArea {
        id: card
        property bool selected: false
        property string label
        default property alias art: artHolder.data
        readonly property real skew: Math.tan((Theme.rice.ribbonSkew ?? -14) * Math.PI / 180)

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
            transform: Matrix4x4 { matrix: Qt.matrix4x4(1, card.skew, 0, -card.skew * card.height / 2, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1) }

            Item {
                id: artHolder
                anchors { fill: parent; leftMargin: -28; rightMargin: -28 }
                transform: Matrix4x4 { matrix: Qt.matrix4x4(1, -card.skew, 0, card.skew * card.height / 2, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1) }
            }

            Rectangle {
                anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
                height: 32
                opacity: card.selected || card.containsMouse ? 1 : 0
                color: Qt.alpha("#000000", 0.62)

                Txt {
                    anchors { fill: parent; leftMargin: 18; rightMargin: 14 }
                    text: card.label
                    color: "#ffffff"
                    font.pixelSize: Theme.fontSmall
                    font.weight: Font.DemiBold
                }
            }
        }
    }
}
