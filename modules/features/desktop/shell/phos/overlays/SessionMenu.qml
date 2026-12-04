pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import qs.theme
import qs.services
import qs.components

Overlay {
    id: root

    property int current: 0

    name: "session"
    onOpened: {
        current = 0;
        focusTarget.forceActiveFocus();
    }

    Item {
        id: focusTarget

        anchors.fill: parent
        focus: true
        Keys.onPressed: event => {
            if (event.key === Qt.Key_Left || event.key === Qt.Key_H)
                root.current = (root.current + Session.actions.length - 1) % Session.actions.length;
            else if (event.key === Qt.Key_Right || event.key === Qt.Key_L || event.key === Qt.Key_Tab)
                root.current = (root.current + 1) % Session.actions.length;
            else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter || event.key === Qt.Key_Space)
                Session.run(Session.actions[root.current].key);
            else if (event.key === Qt.Key_Escape)
                Panels.overlay = "";
            else
                return;
            event.accepted = true;
        }
    }

    ColumnLayout {
        anchors.centerIn: parent
        spacing: 28

        Txt {
            Layout.alignment: Qt.AlignHCenter
            text: "See you soon"
            font.pixelSize: Theme.fontHeadline
            font.weight: Font.DemiBold
            color: "#ffffff"
        }

        RowLayout {
            spacing: 18

            Repeater {
                model: Session.actions

                ColumnLayout {
                    id: action

                    required property var modelData
                    required property int index
                    readonly property bool selected: root.current === index

                    spacing: 10
                    opacity: root.open ? 1 : 0
                    scale: root.open ? 1 : 0.8

                    Behavior on opacity {
                        NumberAnimation {
                            duration: Theme.durationSlow
                            easing.type: Easing.OutCubic
                        }
                    }
                    Behavior on scale {
                        SequentialAnimation {
                            PauseAnimation {
                                duration: root.open ? action.index * 30 : 0
                            }
                            NumberAnimation {
                                duration: Theme.durationSlow
                                easing.type: Easing.OutBack
                                easing.overshoot: 1.6
                            }
                        }
                    }

                    Clickable {
                        Layout.preferredWidth: 96
                        Layout.preferredHeight: 96
                        radius: 32
                        restColor: Theme.panel
                        highlighted: action.selected
                        onEntered: root.current = action.index
                        onClicked: Session.run(action.modelData.key)

                        Icon {
                            anchors.centerIn: parent
                            name: action.modelData.icon
                            size: 38
                            filled: action.selected
                            color: action.selected ? Theme.onAccent : Theme.text
                        }
                    }

                    Txt {
                        Layout.alignment: Qt.AlignHCenter
                        text: action.modelData.label
                        color: "#ffffff"
                        font.weight: action.selected ? Font.DemiBold : Font.Normal
                    }
                }
            }
        }
    }
}
