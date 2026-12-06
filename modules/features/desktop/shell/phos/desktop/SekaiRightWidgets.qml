pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.theme
import qs.services
import qs.components

ColumnLayout {
    id: root

    readonly property int cardWidth: 320
    readonly property int dayPercent: Math.round(((Shell.now.getHours() * 60 + Shell.now.getMinutes()) / 1440) * 100)
    readonly property string greeting: {
        const h = Shell.now.getHours();
        return h < 12 ? "GOOD MORNING" : h < 18 ? "GOOD AFTERNOON" : "GOOD EVENING";
    }

    spacing: 14

    SekaiCard {
        implicitWidth: root.cardWidth
        implicitHeight: profileCol.implicitHeight + 24

        ColumnLayout {
            id: profileCol
            anchors { fill: parent; margins: 12 }
            spacing: 10

            Rectangle {
                Layout.fillWidth: true
                implicitHeight: 54
                radius: 14
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0; color: Theme.bannerTint }
                    GradientStop { position: 1; color: Theme.bannerSecondary }
                }
                border.width: 2
                border.color: Theme.frame

                RowLayout {
                    anchors { fill: parent; leftMargin: 10; rightMargin: 10 }
                    spacing: 10

                    Rectangle {
                        implicitWidth: 36
                        implicitHeight: 36
                        radius: 12
                        color: Theme.frame

                        Icon { anchors.centerIn: parent; name: "auto_awesome"; size: 20; color: Theme.accent }
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: -1

                        Txt { text: Quickshell.env("USER") || "paul"; font.pixelSize: 15; font.weight: Font.ExtraBold; color: Theme.frame }
                        Txt { text: "@phos · Hyprland"; font.pixelSize: 10; font.weight: Font.Bold; color: Theme.textMuted }
                    }

                    Rectangle {
                        implicitWidth: greetTxt.implicitWidth + 14
                        implicitHeight: 22
                        radius: 999
                        color: Theme.frame

                        Txt {
                            id: greetTxt
                            anchors.centerIn: parent
                            text: root.greeting
                            font.pixelSize: 9
                            font.weight: Font.ExtraBold
                            color: "#ffffff"
                        }
                    }
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 6

                BadgeTile { label: "UPTIME"; value: SystemMetrics.uptimeLabel; bg: Theme.frame; fg: "#ffffff" }
                BadgeTile { label: "CPU"; value: `${SystemMetrics.cpuPercent}%`; bg: Theme.bannerTint; fg: Theme.frame }
                BadgeTile { label: "RAM"; value: `${SystemMetrics.memoryPercent}%`; bg: Theme.bannerSecondary; fg: Theme.frame }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                Txt { text: "TODAY"; font.pixelSize: 9; font.weight: Font.ExtraBold; color: Theme.textMuted }

                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: 10
                    radius: 5
                    color: Theme.surfaceHigh
                    border.width: 1.5
                    border.color: Theme.frame

                    Rectangle {
                        width: Math.max(height, parent.width * root.dayPercent / 100)
                        height: parent.height
                        radius: 5
                        color: Theme.accent
                        border.width: 1.5
                        border.color: Theme.frame
                    }
                }

                Rectangle {
                    implicitWidth: 38
                    implicitHeight: 20
                    radius: 999
                    color: Theme.frame

                    Txt {
                        anchors.centerIn: parent
                        text: `${root.dayPercent}%`
                        font.pixelSize: 9
                        font.weight: Font.ExtraBold
                        color: "#ffffff"
                    }
                }
            }
        }
    }

    SekaiClock {
        showWeatherPill: false
    }

    SekaiCard {
        implicitWidth: root.cardWidth
        implicitHeight: todoCol.implicitHeight + 24

        ColumnLayout {
            id: todoCol
            anchors { fill: parent; margins: 12 }
            spacing: 8

            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                Rectangle {
                    implicitWidth: 26
                    implicitHeight: 26
                    radius: 8
                    color: Theme.bannerTint
                    border.width: 1.5
                    border.color: Theme.frame

                    Icon { anchors.centerIn: parent; name: "checklist"; size: 16; color: Theme.frame }
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: -2

                    Txt { text: "To-Do"; font.pixelSize: 14; font.weight: Font.ExtraBold; color: Theme.frame }
                    Txt { text: `${Todos.remainingCount} left`; font.pixelSize: 10; color: Theme.textMuted }
                }

                Clickable {
                    visible: Todos.doneCount > 0
                    implicitWidth: clearLabel.implicitWidth + 14
                    implicitHeight: 22
                    radius: 999
                    restColor: Theme.surfaceHigh
                    showBorder: true
                    onClicked: Todos.clearDone()

                    Txt {
                        id: clearLabel
                        anchors.centerIn: parent
                        text: `clear done (${Todos.doneCount})`
                        font.pixelSize: 10
                        font.weight: Font.Bold
                        color: Theme.frame
                    }
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 5

                Repeater {
                    model: Todos.items.slice(0, 5)

                    RowLayout {
                        id: todoRow
                        required property var modelData
                        required property int index
                        Layout.fillWidth: true
                        spacing: 8

                        Clickable {
                            implicitWidth: 20
                            implicitHeight: 20
                            radius: 6
                            restColor: todoRow.modelData.done ? Theme.accent : Theme.surfaceHigh
                            showBorder: true
                            onClicked: Todos.toggle(todoRow.index)

                            Icon {
                                anchors.centerIn: parent
                                visible: todoRow.modelData.done
                                name: "check"
                                size: 14
                                color: Theme.frame
                            }
                        }

                        Txt {
                            Layout.fillWidth: true
                            text: todoRow.modelData.text
                            font.pixelSize: 12
                            font.weight: Font.Medium
                            font.strikeout: todoRow.modelData.done
                            color: todoRow.modelData.done ? Theme.textFaint : Theme.text
                        }

                        IconButton {
                            implicitWidth: 20
                            implicitHeight: 20
                            icon: "close"
                            iconSize: 13
                            iconColor: Theme.textFaint
                            onClicked: Todos.remove(todoRow.index)
                        }
                    }
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 6

                Field {
                    id: todoInput
                    Layout.fillWidth: true
                    implicitHeight: 32
                    radius: 10
                    autoFocus: false
                    placeholder: "add a task…"
                    onAccepted: {
                        Todos.add(text);
                        text = "";
                    }
                }

                IconButton {
                    implicitWidth: 32
                    implicitHeight: 32
                    radius: 10
                    restColor: Theme.bannerTint
                    showBorder: true
                    icon: "add"
                    iconSize: 18
                    iconColor: Theme.frame
                    onClicked: {
                        Todos.add(todoInput.text);
                        todoInput.text = "";
                    }
                }
            }
        }
    }

    component SekaiCard: Item {
        default property alias body: surface.data

        Rectangle {
            x: 0
            y: 5
            width: parent.width
            height: parent.height
            radius: 18
            color: Theme.shadowColor
        }

        Rectangle {
            id: surface
            anchors.fill: parent
            radius: 18
            color: Theme.surface
            border.width: 2
            border.color: Theme.frame
        }
    }

    component BadgeTile: Rectangle {
        id: badge
        property string label
        property string value
        property color bg
        property color fg

        Layout.fillWidth: true
        implicitHeight: 42
        radius: 11
        color: bg
        border.width: 2
        border.color: Theme.frame

        ColumnLayout {
            anchors.centerIn: parent
            spacing: -1

            Txt {
                Layout.alignment: Qt.AlignHCenter
                text: badge.label
                font.pixelSize: 8
                font.weight: Font.ExtraBold
                color: Qt.alpha(badge.fg, 0.78)
            }
            Txt {
                Layout.alignment: Qt.AlignHCenter
                text: badge.value
                font.pixelSize: 13
                font.weight: Font.ExtraBold
                color: badge.fg
            }
        }
    }
}
