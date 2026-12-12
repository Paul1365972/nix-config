pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.theme
import qs.services
import qs.components

Overlay {
    id: root

    readonly property int columns: width < 720 ? 3 : 5
    readonly property int rows: Math.ceil(workspaces.numbered.length / columns)
    readonly property int gap: width < 960 ? 10 : 16
    readonly property var cards: workspaces.numbered.concat(workspaces.special)
    readonly property real aspect: workspaces.focusedFrame.width / workspaces.focusedFrame.height
    readonly property real cellWidth: Math.max(1, Math.min(300, (width - 56 - gap * (columns - 1)) / columns, (height - 164 - gap * rows) * aspect / (rows + 1)))
    readonly property real cellHeight: cellWidth / aspect
    readonly property real gridWidth: columns * cellWidth + (columns - 1) * gap

    property string workspaceKey: String(workspaces.focusedId)
    property string address: ""
    property var carried: null
    property point carriedAt
    readonly property string query: search.text.trim().toLowerCase()
    readonly property var matches: query ? workspaces.windows.filter(window =>
        cards.some(card => card.key === window.workspaceKey) &&
        (window.title + " " + window.application).toLowerCase().includes(query)) : []
    readonly property var selected: query ? matches.find(window => window.address === address) ?? matches[0]
                                         : current.windows.find(window => window.address === address)
    readonly property int cursor: Math.max(0, cards.findIndex(card => card.key === (query ? selected?.workspaceKey : workspaceKey)))
    readonly property var current: cards[cursor]

    function step(right: int, down: int): void {
        if (query) {
            cycleWindow(right || down);
            return;
        }
        const numbered = workspaces.numbered.length;
        const aside = workspaces.special.length;
        const special = cursor >= numbered;
        let next = cursor;
        if (right !== 0) {
            const count = special ? aside : numbered;
            const start = special ? numbered : 0;
            next = start + (cursor - start + right + count) % count;
        } else if (special) {
            if (down < 0)
                next = Math.min(numbered - 1, (rows - 1) * columns + cursor - numbered);
        } else if (down > 0 && cursor >= (rows - 1) * columns) {
            next = numbered + Math.min(cursor % columns, aside - 1);
        } else if (cursor + down * columns >= 0) {
            next = Math.min(numbered - 1, cursor + down * columns);
        }
        workspaceKey = cards[next].key;
        address = "";
    }

    function cycleWindow(direction: int): void {
        const windows = query ? matches : current.windows;
        if (!windows.length)
            return;
        const index = windows.indexOf(selected);
        const start = index < 0 && direction < 0 ? 0 : index;
        address = windows[(start + direction + windows.length) % windows.length].address;
    }

    function jump(workspace: var): void {
        workspaces.activate(workspace);
        Shell.close();
    }

    function show(window: var): void {
        workspaces.focus(window);
        Shell.close();
    }

    function confirm(): void {
        if (selected)
            show(selected);
        else if (!query)
            jump(current);
    }

    name: "overview"
    Component.onCompleted: workspaces.refresh()

    OverviewData { id: workspaces }

    Card {
        anchors.centerIn: board
        width: board.width + 32
        height: board.height + 32
        color: Qt.alpha(Theme.background, 0.96)
    }

    Column {
        id: board
        anchors.centerIn: parent
        width: Math.min(root.width - 40, Math.max(root.gridWidth, 540))
        spacing: 14
        focus: true

        Keys.onPressed: event => {
            const digit = event.key - Qt.Key_0;
            if (event.key === Qt.Key_Escape && search.input.activeFocus) {
                search.text = "";
                board.forceActiveFocus();
            } else if (event.key === Qt.Key_Left || event.key === Qt.Key_H)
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
            else if (digit >= 0 && digit <= 9 && !search.input.activeFocus) {
                const id = digit || 10;
                const target = { id: id, key: String(id) };
                if (event.modifiers & Qt.ControlModifier) {
                    if (root.selected)
                        workspaces.move(root.selected, target);
                } else {
                    root.jump(target);
                }
            } else if (event.key === Qt.Key_Slash || event.matches(StandardKey.Find)) {
                search.input.forceActiveFocus();
            } else if (!search.input.activeFocus && /^[^\x00-\x1f\x7f]/.test(event.text) && !(event.modifiers & (Qt.ControlModifier | Qt.AltModifier | Qt.MetaModifier))) {
                search.input.forceActiveFocus();
                search.input.insert(0, event.text);
            } else {
                return;
            }
            event.accepted = true;
        }

        RowLayout {
            width: parent.width
            spacing: 18

            Txt {
                Layout.fillWidth: true
                Layout.minimumWidth: 0
                font.pixelSize: Theme.fontTitle
                font.weight: Font.DemiBold
                text: root.query && !root.selected ? "No matching windows" : root.selected?.title || (root.current.special ? root.current.label : "Workspace " + root.current.label)
            }

            Txt {
                visible: root.query !== "" && root.matches.length > 0
                text: (root.matches.indexOf(root.selected) + 1) + " / " + root.matches.length
                color: Theme.textMuted
            }

            Field {
                id: search
                Layout.preferredWidth: Math.min(300, board.width * 0.48)
                autoFocus: false
                icon: "search"
                placeholder: "Find a window    /"
                onTextChanged: root.address = ""
                onAccepted: root.confirm()
            }
        }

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
            width: parent.width
            text: "Set aside"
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
        Txt {
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            color: Theme.textMuted
            font.pixelSize: Theme.fontSmall
            text: search.input.activeFocus ? "Tab   Next match       Enter   Open       Esc   Clear" : "Arrows   Workspace       Tab   Window       Enter   Open       " + (root.selected ? "Ctrl + number   Move" : "Drag to move")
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

            AppIcon {
                anchors.verticalCenter: parent.verticalCenter
                size: 20
                application: root.carried?.application ?? ""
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
        selected: root.cursor === position && (!root.query || Boolean(root.selected))
        matches: root.query ? root.matches : null
        markedWindow: workspace.windows.indexOf(root.selected)
        opacity: !root.query || !empty ? 1 : 0.45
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
        onWindowCancelled: root.carried = null
        onReceived: workspaces.move(root.carried, workspace)
    }
}
