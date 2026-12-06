pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell.Widgets
import qs.theme
import qs.services
import qs.components

ColumnLayout {
    id: root

    readonly property string activeKey: Theme.pendingRice !== "" ? Theme.pendingRice : Theme.rice.key
    readonly property bool isSekai: Theme.rice.key === "sekaipop"
    readonly property bool isTsuki: Theme.rice.key === "tsuki"

    spacing: 10

    RowLayout {
        Layout.fillWidth: true
        spacing: 8

        Label { text: "RICE" }

        Repeater {
            model: Theme.rices

            Clickable {
                id: riceChip

                required property var modelData
                readonly property var palette: Theme.resolveRice(modelData.key)
                readonly property bool current: modelData.key === root.activeKey

                implicitWidth: riceRow.implicitWidth + 24
                implicitHeight: 36
                restColor: Theme.surfaceHigh
                highlighted: current
                showBorder: Theme.borderWidth > 1
                onClicked: Theme.switchTo(modelData.key)

                Row {
                    id: riceRow
                    anchors.centerIn: parent
                    spacing: 8

                    Row {
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: -4

                        Repeater {
                            model: [riceChip.palette.background, riceChip.palette.accent, riceChip.palette.secondary]

                            Rectangle {
                                required property var modelData

                                width: 13
                                height: 13
                                radius: 6.5
                                color: modelData
                                border.width: 1
                                border.color: riceChip.palette.frame
                            }
                        }
                    }

                    Txt {
                        anchors.verticalCenter: parent.verticalCenter
                        text: riceChip.modelData.name
                        color: riceChip.current ? Theme.accentText : Theme.text
                        font.pixelSize: Theme.fontSmall + 1
                        font.weight: Font.Bold
                    }
                }
            }
        }

        Item { Layout.fillWidth: true }

        Clickable {
            id: accentToggle

            enabled: Wallpapers.usingImage
            opacity: enabled ? 1 : 0.4
            implicitWidth: accentRow.implicitWidth + 24
            implicitHeight: 36
            restColor: Theme.surfaceHigh
            highlighted: enabled && Settings.accentFromWallpaper
            showBorder: Theme.borderWidth > 1
            onClicked: Settings.accentFromWallpaper = !Settings.accentFromWallpaper

            Row {
                id: accentRow
                anchors.centerIn: parent
                spacing: 6

                Icon {
                    anchors.verticalCenter: parent.verticalCenter
                    name: "colorize"
                    size: 16
                    color: accentToggle.highlighted ? Theme.accentText : Theme.textMuted
                }

                Txt {
                    anchors.verticalCenter: parent.verticalCenter
                    text: "Accent from wallpaper"
                    color: accentToggle.highlighted ? Theme.accentText : Theme.text
                    font.pixelSize: Theme.fontSmall
                    font.weight: Font.DemiBold
                }
            }
        }
    }

    RowLayout {
        visible: root.isSekai
        Layout.fillWidth: true
        Layout.fillHeight: true
        spacing: 8

        Label {
            Layout.alignment: Qt.AlignTop
            text: "GROUP"
        }

        Repeater {
            model: Theme.sekaiGroups

            MouseArea {
                id: groupCard

                required property var modelData
                readonly property bool current: modelData.key === Settings.sekaiGroup

                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.minimumWidth: 60
                Layout.maximumWidth: 132
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: Settings.sekaiGroup = modelData.key

                ClippingRectangle {
                    anchors { fill: parent; topMargin: groupCard.containsMouse || groupCard.current ? 0 : 4 }
                    radius: Math.min(14, Theme.radius)
                    color: Settings.sekaiDark ? groupCard.modelData.darkSurface : groupCard.modelData.deep
                    border.width: groupCard.current ? 3 : 1.5
                    border.color: groupCard.current ? Theme.accentInk : groupCard.modelData.border

                    Behavior on anchors.topMargin { NumberAnimation { duration: Theme.durationFast; easing.type: Easing.OutCubic } }

                    Row {
                        anchors { left: parent.left; right: parent.right; top: parent.top; bottom: groupLabel.top }

                        Repeater {
                            model: [groupCard.modelData.a, groupCard.modelData.b, groupCard.modelData.banner]

                            Rectangle {
                                required property var modelData

                                width: parent.width / 3
                                height: parent.height
                                color: modelData
                            }
                        }
                    }

                    Txt {
                        id: groupLabel
                        anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
                        height: 26
                        horizontalAlignment: Text.AlignHCenter
                        text: groupCard.modelData.shortName
                        color: "#ffffff"
                        font.pixelSize: Theme.fontSmall
                        font.weight: Font.ExtraBold
                    }

                    Rectangle {
                        visible: groupCard.current
                        anchors { right: parent.right; top: parent.top; margins: 5 }
                        width: 18
                        height: 18
                        radius: 9
                        color: "#ffffff"

                        Icon {
                            anchors.centerIn: parent
                            name: "check"
                            size: 14
                            color: groupCard.modelData.deep
                        }
                    }
                }
            }
        }

        Segmented {
            Layout.alignment: Qt.AlignVCenter
            Layout.preferredWidth: 180
            Layout.preferredHeight: 36
            options: [
                { key: "light", label: "Light", icon: "light_mode" },
                { key: "dark", label: "Dark", icon: "dark_mode" }
            ]
            currentKey: Settings.sekaiDark ? "dark" : "light"
            onSelected: key => Settings.sekaiDark = key === "dark"
        }
    }

    RowLayout {
        visible: root.isTsuki
        Layout.fillWidth: true
        Layout.fillHeight: true
        spacing: 12

        Label { text: "VARIANT" }

        Segmented {
            Layout.preferredWidth: 360
            Layout.preferredHeight: 36
            options: [
                { key: "noir", label: "Tsuki Noir", icon: "dark_mode" },
                { key: "parchment", label: "YoRHa Parchment", icon: "light_mode" }
            ]
            currentKey: Settings.tsukiParchment ? "parchment" : "noir"
            onSelected: key => Settings.tsukiParchment = key === "parchment"
        }

        Item { Layout.fillWidth: true }
    }

    RowLayout {
        visible: !root.isSekai && !root.isTsuki
        Layout.fillWidth: true
        Layout.fillHeight: true
        spacing: 10

        Icon {
            name: "style"
            size: 22
            color: Theme.accentInk
        }

        Txt {
            Layout.fillWidth: true
            text: `${Theme.rice.name}: ${Theme.rice.mood}. Group palettes live in SekaiPop, the parchment variant in Tsuki.`
            color: Theme.textMuted
        }
    }

    component Label: Txt {
        color: Theme.textMuted
        font.pixelSize: 11
        font.weight: Font.ExtraBold
        font.letterSpacing: 1.3
    }
}
