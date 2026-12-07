pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import qs.theme
import qs.services
import qs.components

Column {
    id: root

    readonly property bool pending: Firmware.updates.length > 0

    visible: Firmware.answered
    spacing: Theme.spacing

    SectionTag {
        width: parent.width
        text: "Firmware"
        detail: Firmware.checking ? "Checking…" : `Checked ${Qt.formatTime(Firmware.checkedAt, "HH:mm")}`
    }

    Repeater {
        model: Firmware.updates

        RowLayout {
            id: update

            required property var modelData

            width: root.width
            height: 26
            spacing: 8

            Icon {
                Layout.leftMargin: 2
                name: "upgrade"
                size: 17
                color: Theme.accentInk
            }

            Txt {
                Layout.fillWidth: true
                text: update.modelData.name
                font.pixelSize: Theme.fontSmall + 1
                font.weight: Font.DemiBold
            }

            Txt {
                Layout.rightMargin: 4
                text: `${update.modelData.current} → ${update.modelData.next}`
                color: Theme.textMuted
                font.pixelSize: Theme.fontSmall
            }
        }
    }

    RowLayout {
        width: parent.width
        height: 30
        spacing: 8

        StateMark {
            visible: !root.pending
            Layout.leftMargin: 4
        }

        Txt {
            Layout.fillWidth: true
            Layout.leftMargin: root.pending ? 4 : 0
            text: root.pending ? "Opens a terminal to install" : "Every device runs its latest firmware"
            color: Theme.textMuted
            font.pixelSize: Theme.fontSmall
        }

        Chip {
            visible: root.pending
            implicitHeight: 30
            icon: "system_update_alt"
            label: "Update"
            highlighted: true
            onClicked: {
                Firmware.install();
                Shell.active = "";
            }
        }

        IconButton {
            implicitWidth: 30
            implicitHeight: 30
            icon: "refresh"
            iconSize: 17
            iconColor: Theme.textMuted
            enabled: !Firmware.checking
            onClicked: Firmware.check()
        }
    }
}
