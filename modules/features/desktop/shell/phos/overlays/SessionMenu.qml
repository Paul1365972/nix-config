pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import qs.theme
import qs.services
import qs.components

Overlay {
    id: root

    property int current: 0
    property int target: -1
    property point rest: Qt.point(-1, -1)
    property bool pointing: false

    readonly property var actions: [
        { key: "lock", label: "Lock", icon: "lock", run: () => Session.lock() },
        { key: "sleep", label: "Sleep", icon: "bedtime", run: () => Session.sleep() },
        { key: "logOut", label: "Log out", icon: "logout", run: () => Session.logOut() },
        { key: "restart", label: "Restart", icon: "restart_alt", run: () => Session.restart() },
        { key: "shutDown", label: "Shut down", icon: "power_settings_new", run: () => Session.shutDown() }
    ]
    readonly property var targets: Session.restartTargets
    readonly property bool branching: actions[current].key === "restart" && targets.length > 0

    function run(action: var): void {
        Shell.active = "";
        action.run();
    }

    function restartInto(key: string): void {
        Shell.active = "";
        Session.restartInto(key);
    }

    function pointed(position: point): bool {
        if (rest.x < 0)
            rest = position;
        pointing = pointing || Math.hypot(position.x - rest.x, position.y - rest.y) > 4;
        return pointing;
    }

    function step(delta: int): void {
        if (target < 0)
            current = (current + delta + actions.length) % actions.length;
        else
            target = (target + delta + targets.length) % targets.length;
    }

    name: "session"

    onBranchingChanged: target = -1
    Component.onCompleted: {
        current = Math.max(0, actions.findIndex(action => action.key === Shell.sessionChoice));
        Shell.sessionChoice = "";
        Session.refresh();
    }

    Item {
        anchors.fill: parent
        focus: true
        Keys.onPressed: event => {
            if (event.key === Qt.Key_Left || event.key === Qt.Key_H || event.key === Qt.Key_Backtab)
                root.step(-1);
            else if (event.key === Qt.Key_Right || event.key === Qt.Key_L || event.key === Qt.Key_Tab)
                root.step(1);
            else if ((event.key === Qt.Key_Down || event.key === Qt.Key_J) && root.branching)
                root.target = Math.max(0, root.target);
            else if (event.key === Qt.Key_Up || event.key === Qt.Key_K)
                root.target = -1;
            else if ((event.key === Qt.Key_Return || event.key === Qt.Key_Enter || event.key === Qt.Key_Space) && root.target >= 0)
                root.restartInto(root.targets[root.target].key);
            else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter || event.key === Qt.Key_Space)
                root.run(root.actions[root.current]);
            else
                return;
            event.accepted = true;
        }
    }

    Card {
        anchors.horizontalCenter: parent.horizontalCenter
        y: Math.round((parent.height - actionsRow.implicitHeight - 40) / 2)
        width: actionsRow.implicitWidth + 44
        height: actionsRow.implicitHeight + 40 + branch.height + (root.branching ? 20 : 0)

        Behavior on height { NumberAnimation { duration: Theme.duration; easing.type: Easing.OutCubic } }

        MouseArea { anchors.fill: parent }

        RowLayout {
            id: actionsRow
            anchors { horizontalCenter: parent.horizontalCenter; top: parent.top; topMargin: 20 }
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
                        id: button
                        Layout.preferredWidth: 92
                        Layout.preferredHeight: 92
                        radius: Theme.radiusLarge
                        restColor: Theme.surfaceHigh
                        highlighted: action.selected && root.target < 0
                        showBorder: Theme.borderWidth > 1 || (action.selected && root.target >= 0)
                        tactileShadow: Theme.hardShadow > 0
                        onPositionChanged: mouse => {
                            if (!root.pointed(mapToItem(null, mouse.x, mouse.y)))
                                return;
                            root.current = action.index;
                            root.target = -1;
                        }
                        onClicked: root.run(action.modelData)

                        Icon {
                            anchors.centerIn: parent
                            name: action.modelData.icon
                            size: 36
                            filled: action.selected
                            color: button.highlighted ? Theme.accentText : Theme.text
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

        Item {
            id: branch
            anchors { left: parent.left; right: parent.right; top: actionsRow.bottom; leftMargin: 22; rightMargin: 22 }
            height: root.branching ? heading.implicitHeight + choices.implicitHeight + 24 : 0
            opacity: root.branching ? 1 : 0
            clip: true

            Behavior on opacity { NumberAnimation { duration: Theme.duration } }

            SectionTag {
                id: heading
                anchors { left: parent.left; right: parent.right; top: parent.top; topMargin: 14 }
                text: "Restart into"
            }

            RowLayout {
                id: choices
                anchors { left: parent.left; right: parent.right; top: heading.bottom; topMargin: 10 }
                spacing: 8

                Repeater {
                    model: root.targets

                    Chip {
                        id: choice
                        required property var modelData
                        required property int index

                        Layout.fillWidth: true
                        implicitHeight: 40
                        icon: modelData.icon
                        label: modelData.label
                        highlighted: root.target === index
                        onPositionChanged: mouse => {
                            if (root.pointed(mapToItem(null, mouse.x, mouse.y)))
                                root.target = index;
                        }
                        onClicked: root.restartInto(modelData.key)
                    }
                }
            }
        }
    }
}
