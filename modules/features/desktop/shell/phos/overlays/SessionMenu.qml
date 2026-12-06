pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.theme
import qs.services
import qs.components

Overlay {
    id: root

    property int current: 0
    readonly property var actions: [
        { label: "Lock", icon: "lock", command: ["loginctl", "lock-session"] },
        { label: "Sleep", icon: "bedtime", command: ["systemctl", "suspend"] },
        { label: "Log out", icon: "logout", command: ["uwsm", "stop"] },
        { label: "Windows", icon: "sports_esports", command: ["systemctl", "reboot", "--boot-loader-entry=auto-windows"] },
        { label: "Restart", icon: "restart_alt", command: ["systemctl", "reboot"] },
        { label: "Shut down", icon: "power_settings_new", command: ["systemctl", "poweroff"] }
    ]

    function run(action: var): void {
        Shell.active = "";
        Quickshell.execDetached(action.command);
    }

    name: "session"

    Item {
        anchors.fill: parent
        focus: true
        Keys.onPressed: event => {
            if (event.key === Qt.Key_Left || event.key === Qt.Key_H)
                root.current = (root.current + root.actions.length - 1) % root.actions.length;
            else if (event.key === Qt.Key_Right || event.key === Qt.Key_L || event.key === Qt.Key_Tab)
                root.current = (root.current + 1) % root.actions.length;
            else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter || event.key === Qt.Key_Space)
                root.run(root.actions[root.current]);
            else
                return;
            event.accepted = true;
        }
    }

    Card {
        anchors.centerIn: parent
        width: actionsRow.implicitWidth + 44
        height: actionsRow.implicitHeight + 40

        MouseArea { anchors.fill: parent }

        RowLayout {
            id: actionsRow
            anchors.centerIn: parent
            spacing: 16

            Repeater {
                model: root.actions

                ColumnLayout {
                    id: action
                    required property var modelData
                    required property int index
                    readonly property bool selected: root.current === index

                    spacing: 10

                    Clickable {
                        Layout.preferredWidth: 92
                        Layout.preferredHeight: 92
                        radius: Theme.radiusLarge
                        restColor: Theme.surfaceHigh
                        highlighted: action.selected
                        tactileShadow: Theme.hardShadow > 0
                        showBorder: Theme.borderWidth > 1
                        onEntered: root.current = action.index
                        onClicked: root.run(action.modelData)

                        Icon {
                            anchors.centerIn: parent
                            name: action.modelData.icon
                            size: 36
                            filled: action.selected
                            color: action.selected ? Theme.accentText : Theme.text
                        }
                    }

                    Txt {
                        Layout.alignment: Qt.AlignHCenter
                        text: action.modelData.label
                        color: action.selected ? Theme.text : Theme.textMuted
                        font.weight: action.selected ? Font.Bold : Font.Medium
                    }
                }
            }
        }
    }
}
