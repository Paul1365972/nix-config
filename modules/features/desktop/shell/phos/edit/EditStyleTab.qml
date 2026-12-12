pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell.Widgets
import qs.theme
import qs.services
import qs.components

ColumnLayout {
    id: root

    readonly property bool compact: width < 960
    spacing: 10

    RowLayout {
        Layout.fillWidth: true
        spacing: 8

        Label { text: "STYLE" }

        Repeater {
            model: Theme.styles

            Chip {
                required property var modelData

                implicitHeight: 36
                label: modelData.name
                highlighted: modelData.key === Look.current.style
                onClicked: Look.setStyle(modelData.key)
            }
        }

        Item { Layout.fillWidth: true }

        Chip {
            icon: "motion_photos_off"
            label: root.compact ? "" : "Reduce motion"
            Accessible.name: "Reduce motion"
            keyboard: true
            highlighted: Look.reduceMotion
            onClicked: Look.toggleMotion()
        }

        Chip {
            implicitHeight: 36
            icon: "colorize"
            label: root.compact ? "" : "Accent from wallpaper"
            Accessible.name: "Accent from wallpaper"
            keyboard: true
            enabled: Wallpapers.usingImage
            highlighted: enabled && Look.accentFromWallpaper
            onClicked: Look.setAccentFromWallpaper(!Look.accentFromWallpaper)
        }

        Chip {
            implicitHeight: 36
            icon: "wallpaper"
            label: root.compact ? "" : "Wallpaper"
            Accessible.name: "Wallpaper"
            keyboard: true
            onClicked: Shell.toggle("wallpapers", Shell.screen)
        }
    }

    RowLayout {
        Layout.fillWidth: true
        Layout.fillHeight: true
        spacing: 8

        Label {
            Layout.alignment: Qt.AlignTop
            Layout.topMargin: 4
            text: "PALETTE"
        }

        ListView {
            id: list
            Layout.fillWidth: true
            Layout.fillHeight: true
            orientation: ListView.Horizontal
            spacing: 8
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            model: Theme.palettesOf(Look.styleKey)

            WheelHandler {
                onWheel: event => {
                    const delta = event.angleDelta.y !== 0 ? event.angleDelta.y : event.angleDelta.x;
                    list.contentX = Math.max(0, Math.min(Math.max(0, list.contentWidth - list.width), list.contentX - delta));
                }
            }

            delegate: MouseArea {
                id: card

                required property var modelData
                readonly property var colors: Theme.resolve(Look.styleKey, modelData.key, Look.bar)
                readonly property bool current: modelData.key === Look.paletteKey

                width: 124
                height: list.height
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: Look.setPalette(modelData.key)

                ClippingRectangle {
                    anchors { fill: parent; topMargin: card.containsMouse || card.current ? 0 : 4 }
                    radius: Math.min(14, Theme.radius)
                    color: card.colors.background
                    border.width: card.current ? 3 : 1.5
                    border.color: card.current ? Theme.accentInk : card.colors.frame

                    Behavior on anchors.topMargin { NumberAnimation { duration: Theme.durationFast; easing.type: Easing.OutCubic } }

                    Rectangle {
                        x: 9
                        y: 9
                        width: parent.width - 18
                        height: 12
                        radius: Theme.look.pills ? 6 : 0
                        color: card.colors.barSurface
                        border.width: 1
                        border.color: card.colors.barFrame

                        Rectangle {
                            x: 5
                            anchors.verticalCenter: parent.verticalCenter
                            width: 18
                            height: 4
                            radius: 2
                            color: card.colors.barText
                        }
                    }

                    Rectangle {
                        x: 9
                        y: 27
                        width: parent.width - 18
                        height: parent.height - 27 - 30
                        radius: Math.min(8, Theme.radiusSmall)
                        color: card.colors.surface
                        border.width: 1
                        border.color: card.colors.outline

                        Text {
                            x: 7
                            anchors.verticalCenter: parent.verticalCenter
                            text: "Aa"
                            color: card.colors.text
                            font.family: Theme.displayFamily
                            font.pixelSize: 17
                            font.weight: Theme.look.displayWeight
                        }

                        Row {
                            anchors { right: parent.right; rightMargin: 7; verticalCenter: parent.verticalCenter }
                            spacing: -4

                            Repeater {
                                model: [card.colors.accent, card.colors.secondary, card.colors.warning]

                                Rectangle {
                                    required property var modelData

                                    width: 16
                                    height: 16
                                    radius: 8
                                    color: modelData
                                    border.width: 1.5
                                    border.color: card.colors.surface
                                }
                            }
                        }
                    }

                    Text {
                        anchors { left: parent.left; right: parent.right; bottom: parent.bottom; leftMargin: 10; rightMargin: 10; bottomMargin: 8 }
                        text: card.modelData.name
                        color: card.colors.text
                        elide: Text.ElideRight
                        font.family: Theme.fontFamily
                        font.pixelSize: Theme.fontSmall
                        font.weight: Font.Bold
                    }

                    Rectangle {
                        visible: card.current
                        anchors { right: parent.right; bottom: parent.bottom; margins: 7 }
                        width: 16
                        height: 16
                        radius: 8
                        color: card.colors.accent

                        Icon {
                            anchors.centerIn: parent
                            name: "check"
                            size: 12
                            color: card.colors.accentText
                        }
                    }
                }
            }
        }
    }

    component Label: Txt {
        Layout.preferredWidth: 62
        color: Theme.textMuted
        font.pixelSize: 11
        font.weight: Font.ExtraBold
        font.letterSpacing: 1.3
    }
}
