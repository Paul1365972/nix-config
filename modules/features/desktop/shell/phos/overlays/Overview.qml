pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Widgets
import qs.theme
import qs.services
import qs.components

Overlay {
    id: root

    readonly property int columns: 5
    readonly property int gap: 16
    readonly property var cards: workspaces.numbered.concat(workspaces.special)
    readonly property real cellWidth: Math.min(300, (width - 96 - gap * (columns - 1)) / columns)
    readonly property real cellHeight: cellWidth * workspaces.focusedFrame.height / workspaces.focusedFrame.width

    property int cursor: Math.max(0, workspaces.focusedId - 1)
    property int markedWindow: -1
    property var carried: null
    property point carriedAt

    function step(right: int, down: int): void {
        const numbered = workspaces.numbered.length;
        const aside = workspaces.special.length;
        markedWindow = -1;
        if (cursor >= numbered) {
            if (down < 0)
                cursor = numbered - columns + Math.min(cursor - numbered, columns - 1);
            else if (right !== 0)
                cursor = numbered + (cursor - numbered + right + aside) % aside;
        } else if (down !== 0) {
            const next = cursor + down * columns;
            if (next >= numbered)
                cursor = numbered + Math.min(cursor % columns, aside - 1);
            else if (next >= 0)
                cursor = next;
        } else {
            cursor = (cursor + right + numbered) % numbered;
        }
    }

    function cycleWindow(direction: int): void {
        const count = cards[cursor].windows.length;
        if (count > 0)
            markedWindow = (Math.max(markedWindow, direction > 0 ? -1 : 0) + direction + count) % count;
    }

    function jump(workspace: var): void {
        workspaces.activate(workspace);
        Shell.active = "";
    }

    function show(window: var): void {
        workspaces.focus(window);
        Shell.active = "";
    }

    function confirm(): void {
        const card = cards[cursor];
        const window = card.windows[markedWindow];
        if (window)
            show(window);
        else
            jump(card);
    }

    name: "overview"
    Component.onCompleted: workspaces.refresh()

    OverviewData { id: workspaces }

    Item {
        anchors.fill: parent
        focus: true
        Keys.onPressed: event => {
            const digit = event.key - Qt.Key_0;
            if (event.key === Qt.Key_Left || event.key === Qt.Key_H)
                root.step(-1, 0);
            else if (event.key === Qt.Key_Right || event.key === Qt.Key_L)
                root.step(1, 0);
            else if (event.key === Qt.Key_Up || event.key === Qt.Key_K)
                root.step(0, -1);
            else if (event.key === Qt.Key_Down || event.key === Qt.Key_J)
                root.step(0, 1);
            else if (event.key === Qt.Key_Tab)
                root.cycleWindow(1);
            else if (event.key === Qt.Key_Backtab)
                root.cycleWindow(-1);
            else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter || event.key === Qt.Key_Space)
                root.confirm();
            else if (digit >= 0 && digit <= 9 && workspaces.numbered[(digit + 9) % 10])
                root.jump(workspaces.numbered[(digit + 9) % 10]);
            else
                return;
            event.accepted = true;
        }
    }

    Column {
        anchors.centerIn: parent
        spacing: 20

        Grid {
            anchors.horizontalCenter: parent.horizontalCenter
            columns: root.columns
            spacing: root.gap

            Repeater {
                model: workspaces.numbered.length

                Workspace {
                    required property int index
                    position: index
                }
            }
        }

        SectionTag {
            anchors.horizontalCenter: parent.horizontalCenter
            width: root.columns * root.cellWidth + (root.columns - 1) * root.gap
            text: "Set aside"
            detail: "Enter jumps · Tab picks a window · drag a window to move it"
        }

        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: root.gap

            Repeater {
                model: workspaces.special.length

                Workspace {
                    required property int index
                    position: workspaces.numbered.length + index
                }
            }
        }
    }

    Card {
        id: ghost

        visible: root.carried !== null
        x: root.carriedAt.x - width / 2
        y: root.carriedAt.y - height / 2
        width: Math.min(260, ghostRow.implicitWidth + 24)
        height: 40
        radius: Theme.radiusFull

        Drag.active: root.carried !== null
        Drag.keys: ["phos-window"]
        Drag.hotSpot.x: width / 2
        Drag.hotSpot.y: height / 2

        Row {
            id: ghostRow
            anchors { left: parent.left; leftMargin: 12; verticalCenter: parent.verticalCenter }
            spacing: 8

            IconImage {
                anchors.verticalCenter: parent.verticalCenter
                implicitSize: 20
                source: root.carried ? Quickshell.iconPath(DesktopEntries.heuristicLookup(root.carried.application)?.icon || root.carried.application, "application-x-executable") : ""
            }

            Txt {
                anchors.verticalCenter: parent.verticalCenter
                width: Math.min(implicitWidth, 200)
                text: root.carried?.title ?? ""
                font.weight: Font.DemiBold
            }
        }
    }

    component Workspace: OverviewWorkspace {
        required property int position

        width: root.cellWidth
        height: root.cellHeight
        workspace: root.cards[position]
        selected: root.cursor === position
        markedWindow: root.markedWindow
        liftedAddress: root.carried?.address ?? ""
        onActivated: root.jump(workspace)
        onWindowActivated: window => root.show(window)
        onWindowLifted: (window, point) => {
            root.carriedAt = point;
            root.carried = window;
        }
        onWindowCarried: point => root.carriedAt = point
        onWindowReleased: {
            ghost.Drag.drop();
            root.carried = null;
        }
        onReceived: workspaces.move(root.carried, workspace)
    }
}
