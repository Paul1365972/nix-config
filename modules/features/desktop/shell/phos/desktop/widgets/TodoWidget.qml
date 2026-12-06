pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import qs.theme
import qs.services
import qs.components
import ".."

WidgetCard {
    id: root

    implicitWidth: 320
    implicitHeight: column.implicitHeight + 24

    ColumnLayout {
        id: column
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

                Icon { anchors.centerIn: parent; name: "checklist"; size: 16; color: root.bannerInk }
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: -2

                Txt { text: "To-Do"; font.pixelSize: 14; font.weight: Font.ExtraBold }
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
                    color: Theme.text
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
                            color: Theme.accentText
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
                iconColor: root.bannerInk
                onClicked: {
                    Todos.add(todoInput.text);
                    todoInput.text = "";
                }
            }
        }
    }
}
