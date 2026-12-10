pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import qs.theme
import qs.services
import qs.components
import "KeyboardLayout.js" as Board

ColumnLayout {
    id: root

    required property var bind
    property var candidate: null
    property var conflicts: []
    property bool capturing: false

    readonly property bool editable: bind !== null && !bind.fixed
    readonly property string note: {
        if (bind === null)
            return "Pick an action from the list or a key on the keyboard. Hold or click modifiers to see their layer.";
        if (bind.fixed)
            return "Mouse binds stay on their buttons.";
        if (capturing)
            return "Press the new keys. Escape cancels.";
        if (conflicts.length > 0)
            return `Already used by ${conflicts.map(other => other.description).join(", ")}.`;
        if (candidate !== null)
            return "Free. Apply to use it.";
        if (bind.pending)
            return "Saved, waiting for Hyprland to load it.";
        return "Press new keys, or click a free key on the keyboard.";
    }

    signal captureRequested
    signal applied(bool takeOver)
    signal discarded
    signal unbound
    signal restored

    spacing: 12

    RowLayout {
        Layout.fillWidth: true
        spacing: 12

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 2

            Txt {
                Layout.fillWidth: true
                text: root.bind?.label ?? "Nothing selected"
                font.pixelSize: Theme.fontTitle
                font.weight: Font.DemiBold
            }

            Txt {
                Layout.fillWidth: true
                text: root.bind === null ? "" : `${root.bind.group}${root.bind.changed ? ` · default ${Board.written(root.bind.standard.mask, root.bind.standard.key)}` : ""}`
                color: Theme.textFaint
                font.pixelSize: Theme.fontSmall
            }
        }

        KeyChord {
            visible: root.bind !== null && !root.bind.unbound
            opacity: root.candidate !== null ? 0.45 : 1
            caps: root.bind !== null && !root.bind.unbound ? Board.caps(root.bind.mask, root.bind.key, Keymap.spellings) : []
        }

        Txt {
            visible: root.bind !== null && root.bind.unbound
            text: "Unbound"
            color: Theme.textFaint
        }

        Icon {
            visible: root.candidate !== null
            name: "arrow_forward"
            size: 18
            color: Theme.textFaint
        }

        KeyChord {
            visible: root.candidate !== null
            caps: root.candidate !== null ? Board.caps(root.candidate.mask, root.candidate.key, Keymap.spellings) : []
        }
    }

    RowLayout {
        Layout.fillWidth: true
        spacing: 8

        Icon {
            visible: root.conflicts.length > 0
            name: "warning"
            size: 18
            color: Theme.warning
        }

        Txt {
            Layout.fillWidth: true
            text: root.note
            color: root.conflicts.length > 0 ? Theme.text : Theme.textMuted
            font.pixelSize: Theme.fontSmall
            wrapMode: Text.WordWrap
            maximumLineCount: 2
        }

        Chip {
            visible: root.editable && root.candidate === null
            icon: "keyboard"
            label: root.capturing ? "Listening…" : "Press new keys"
            highlighted: root.capturing
            onClicked: root.captureRequested()
        }

        Chip {
            visible: root.candidate !== null && root.conflicts.length > 0
            icon: "swap_horiz"
            label: "Take over"
            highlighted: true
            onClicked: root.applied(true)
        }

        Chip {
            visible: root.candidate !== null
            icon: "check"
            label: root.conflicts.length > 0 ? "Keep both" : "Apply"
            highlighted: root.conflicts.length === 0
            onClicked: root.applied(false)
        }

        Chip {
            visible: root.candidate !== null
            icon: "close"
            label: "Discard"
            onClicked: root.discarded()
        }

        Chip {
            visible: root.editable && root.candidate === null && !root.bind.unbound
            icon: "link_off"
            label: "Unbind"
            onClicked: root.unbound()
        }

        Chip {
            visible: root.editable && root.candidate === null && (root.bind.changed || root.bind.pending)
            icon: "restart_alt"
            label: "Default"
            onClicked: root.restored()
        }
    }
}
