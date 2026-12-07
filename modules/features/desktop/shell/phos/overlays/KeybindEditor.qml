pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import qs.theme
import qs.services
import qs.components
import qs.keybinds
import "../keybinds/KeyboardLayout.js" as Board

Overlay {
    id: root

    property string selectedId: ""
    property int sticky: 64
    property int pressed: 0
    property var candidate: null
    property bool capturing: false

    readonly property var selected: Keybinds.find(selectedId)
    readonly property var conflicts: candidate !== null && selected !== null ? Keybinds.conflicts(candidate.mask, candidate.key, selected.id) : []
    readonly property var modifierKeys: ({
        [Qt.Key_Shift]: 1,
        [Qt.Key_Control]: 4,
        [Qt.Key_Alt]: 8,
        [Qt.Key_Meta]: 64,
        [Qt.Key_Super_L]: 64,
        [Qt.Key_Super_R]: 64
    })
    readonly property var modifierFlags: [[Qt.ShiftModifier, 1], [Qt.ControlModifier, 4], [Qt.AltModifier, 8], [Qt.MetaModifier, 64]]

    function maskOf(modifiers: int): int {
        return modifierFlags.reduce((mask, flag) => modifiers & flag[0] ? mask | flag[1] : mask, 0);
    }

    function nameOf(event: var): string {
        const drawn = Board.keyAt(event.nativeScanCode);
        if (drawn)
            return drawn.modifier > 0 ? "" : drawn.name;
        const media = Object.keys(Board.mediaKeys).find(name => Qt[`Key_${name}`] === event.key);
        return media ? Board.mediaKeys[media] : event.nativeScanCode > 0 ? `code:${event.nativeScanCode}` : "";
    }

    function select(bind: var): void {
        selectedId = bind.id;
        candidate = null;
        if (!bind.unbound)
            sticky = bind.mask;
    }

    function listen(active: bool): void {
        if (capturing === active)
            return;
        capturing = active;
        if (active) {
            Keybinds.suspend();
            catcher.forceActiveFocus();
        } else {
            Keybinds.resume();
            search.input.forceActiveFocus();
        }
    }

    name: "keybinds"

    Component.onCompleted: Keybinds.refresh()
    Component.onDestruction: {
        if (capturing)
            Keybinds.resume();
    }

    Card {
        anchors.centerIn: parent
        width: Math.min(1240, parent.width - 64)
        height: Math.min(parent.height - 64, Math.max(column.implicitHeight + 48, 780))
        radius: Theme.radiusLarge

        MouseArea { anchors.fill: parent }

        Keys.onPressed: event => {
            if (root.modifierKeys[event.key] !== undefined)
                root.pressed = root.maskOf(event.modifiers) | root.modifierKeys[event.key];
        }
        Keys.onReleased: event => {
            if (root.modifierKeys[event.key] !== undefined)
                root.pressed = root.maskOf(event.modifiers) & ~root.modifierKeys[event.key];
        }

        Item {
            id: catcher

            Keys.onPressed: event => {
                if (event.key === Qt.Key_Escape) {
                    root.listen(false);
                    event.accepted = true;
                    return;
                }
                const name = root.nameOf(event);
                if (name === "")
                    return;
                root.candidate = { mask: root.maskOf(event.modifiers), key: name };
                root.sticky = root.candidate.mask;
                root.listen(false);
                event.accepted = true;
            }
        }

        ColumnLayout {
            id: column
            anchors.fill: parent
            anchors.margins: 24
            spacing: 18

            RowLayout {
                Layout.fillWidth: true
                spacing: 12

                Icon { name: "keyboard"; size: 28; color: Theme.accentInk }
                Txt { text: "Keybinds"; font.pixelSize: Theme.fontHeadline; font.weight: Font.DemiBold }

                Txt {
                    Layout.fillWidth: true
                    Layout.leftMargin: 8
                    text: Keybinds.failure !== "" ? `Hyprland did not apply the change: ${Keybinds.failure}`
                        : Keybinds.unapplied ? "Some changes are saved but not loaded by Hyprland yet" : ""
                    color: Theme.warning
                    font.pixelSize: Theme.fontSmall
                }

                Field {
                    id: search
                    Layout.preferredWidth: 260
                    implicitHeight: 38
                    icon: "search"
                    placeholder: "Filter actions and keys"
                }

                Chip {
                    visible: Keybinds.overridden
                    icon: "restart_alt"
                    label: "Reset all"
                    onClicked: {
                        root.candidate = null;
                        Keybinds.resetAll();
                    }
                }

                IconButton { icon: "close"; onClicked: Shell.active = "" }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 28

                ColumnLayout {
                    Layout.preferredWidth: 760
                    Layout.maximumWidth: 760
                    Layout.alignment: Qt.AlignTop
                    spacing: 16

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 8

                        Repeater {
                            model: Board.modifiers

                            Chip {
                                required property var modelData
                                label: modelData.label
                                highlighted: ((root.sticky | root.pressed) & modelData.mask) !== 0
                                onClicked: root.sticky ^= modelData.mask
                            }
                        }

                        Txt {
                            Layout.fillWidth: true
                            horizontalAlignment: Text.AlignRight
                            text: "Hold or click modifiers to see what each key does"
                            color: Theme.textFaint
                            font.pixelSize: Theme.fontSmall
                        }
                    }

                    Keyboard {
                        Layout.fillWidth: true
                        binds: Keybinds.binds
                        held: root.sticky | root.pressed
                        selectedId: root.selectedId
                        candidate: root.candidate
                        onModifierToggled: mask => root.sticky ^= mask
                        onKeyPicked: (drawn, bind) => {
                            if (bind)
                                root.select(bind);
                            else if (root.selected !== null && !root.selected.fixed)
                                root.candidate = { mask: root.sticky | root.pressed, key: drawn.name };
                        }
                    }

                    Box {
                        Layout.fillWidth: true
                        implicitHeight: inspector.implicitHeight + 28
                        color: Theme.surface
                        border.width: Theme.borderWidth > 1 ? Theme.borderWidth : 1
                        border.color: root.capturing ? Theme.accentInk : Theme.outline

                        BindInspector {
                            id: inspector
                            anchors { left: parent.left; right: parent.right; top: parent.top; margins: 14 }
                            bind: root.selected
                            candidate: root.candidate
                            conflicts: root.conflicts
                            capturing: root.capturing
                            onCaptureRequested: root.listen(!root.capturing)
                            onApplied: takeOver => {
                                Keybinds.assign(root.selectedId, root.candidate.mask, root.candidate.key, takeOver);
                                root.candidate = null;
                            }
                            onDiscarded: root.candidate = null
                            onUnbound: Keybinds.unbind(root.selectedId)
                            onRestored: Keybinds.reset(root.selectedId)
                        }
                    }
                }

                BindList {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    groups: Keybinds.groups
                    filter: search.text
                    selectedId: root.selectedId
                    onPicked: bind => root.select(bind)
                }
            }
        }
    }
}
