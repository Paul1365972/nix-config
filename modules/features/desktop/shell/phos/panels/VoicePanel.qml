pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import qs.theme
import qs.services
import qs.components

Popout {
    id: root

    readonly property int rowHeight: 40
    readonly property color offInk: Theme.light ? Qt.darker(Theme.error, 1.3) : Theme.error
    readonly property bool speaking: Voice.selfEntry?.speaking ?? false

    name: "voice"
    cardWidth: 338

    RowLayout {
        id: header

        visible: Voice.inCall
        width: parent.width
        spacing: 12

        Avatar {
            visible: Voice.guildIcon !== "" || Voice.guildName !== ""
            size: 36
            radius: Theme.radiusSmall
            source: Voice.guildIcon
            fallbackText: Voice.guildName
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 1

            Txt {
                Layout.fillWidth: true
                text: Voice.channel || "Voice channel"
                font.pixelSize: Theme.fontTitle
                font.weight: Font.Bold
            }

            Txt {
                visible: text !== ""
                Layout.fillWidth: true
                text: Voice.guildName
                color: Theme.textMuted
                font.pixelSize: Theme.fontSmall
            }
        }

        RowLayout {
            spacing: 5
            Icon { name: "group"; size: 18; color: Theme.textMuted }
            Txt { text: Voice.count; color: Theme.textMuted }
        }
    }

    ListView {
        readonly property int available: root.contentLimit - 2 * root.contentSpacing - header.height - footer.height

        visible: Voice.inCall && count > 0
        width: parent.width
        height: Math.max(0, Math.min(available, Math.min(count, 5) * root.rowHeight))
        clip: true
        interactive: contentHeight > height
        boundsBehavior: Flickable.StopAtBounds
        model: Voice.others.length
        ScrollBar.vertical: ScrollBar {}

        delegate: RowLayout {
            id: row

            required property int index
            readonly property var person: Voice.others[index] ?? ({})
            readonly property string statusText: person.deafened ? "Deafened" : person.muted ? "Muted" : person.speaking ? "Speaking" : ""

            width: ListView.view.width
            height: root.rowHeight
            spacing: 16
            Accessible.role: Accessible.ListItem
            Accessible.name: [person.name, statusText].filter(Boolean).join(", ")

            Avatar {
                Layout.leftMargin: 4
                size: 28
                source: row.person.avatar ?? ""
                fallbackText: row.person.name ?? ""
            }

            Txt {
                Layout.fillWidth: true
                text: row.person.name ?? ""
                color: row.person.speaking ? Theme.accentInk : Theme.text
                font.weight: Font.Medium
            }

            Icon {
                Layout.rightMargin: 10
                size: 18
                name: row.person.deafened ? "headset_off" : row.person.muted ? "mic_off" : "graphic_eq"
                color: row.person.speaking ? Theme.accentInk : Theme.textMuted
                opacity: row.statusText ? 1 : 0
            }
        }
    }

    Txt {
        visible: Voice.inCall && Voice.others.length === 0
        width: parent.width
        text: Voice.selfEntry ? "You’re the only one here." : "Waiting for participants…"
        color: Theme.textMuted
    }

    Column {
        id: footer

        visible: Voice.inCall
        width: parent.width
        spacing: 12

        Rectangle {
            width: parent.width
            height: 1
            color: Theme.outline
        }

        RowLayout {
            width: parent.width
            spacing: 6

            Avatar {
                Layout.leftMargin: 2
                Layout.rightMargin: 8
                size: 32
                source: Voice.selfEntry?.avatar ?? ""
                fallbackText: Voice.selfEntry?.name ?? "You"
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 0

                Txt {
                    Layout.fillWidth: true
                    text: Voice.selfEntry?.name ?? "You"
                    font.weight: Font.DemiBold
                }

                Txt {
                    text: Voice.deafened ? "Deafened" : Voice.muted ? "Muted" : root.speaking ? "Speaking" : "Mic on"
                    color: Voice.deafened || Voice.muted ? root.offInk : root.speaking ? Theme.accentInk : Theme.textMuted
                    font.pixelSize: Theme.fontSmall
                }
            }

            VoiceButton {
                label: Voice.muted ? "Unmute" : "Mute"
                icon: Voice.muted ? "mic_off" : "mic"
                off: Voice.muted
                onClicked: Voice.toggleMute()
            }

            VoiceButton {
                label: Voice.deafened ? "Undeafen" : "Deafen"
                icon: Voice.deafened ? "headset_off" : "headphones"
                off: Voice.deafened
                onClicked: Voice.toggleDeafen()
            }
        }
    }

    EmptyState {
        visible: !Voice.inCall
        width: parent.width
        icon: "headset_off"
        title: "Not in a voice channel"
    }

    component VoiceButton: IconButton {
        id: button

        required property string label
        required property bool off

        implicitWidth: 40
        implicitHeight: 38
        radius: Theme.radiusSmall
        restColor: off ? Qt.alpha(Theme.error, 0.15) : Theme.surfaceHigh
        iconColor: highlighted ? Theme.accentText : off ? root.offInk : Theme.text
        activeFocusOnTab: true
        highlighted: activeFocus
        Accessible.role: Accessible.Button
        Accessible.name: label
        Accessible.onPressAction: clicked(null)
        Keys.onSpacePressed: clicked(null)
        Keys.onReturnPressed: clicked(null)

        ToolTip {
            visible: button.containsMouse || button.activeFocus
            x: Math.min(0, (button.width - width) / 2)
            y: -height - 6
            horizontalPadding: 9
            verticalPadding: 5

            contentItem: Txt {
                text: button.label
                font.pixelSize: Theme.fontSmall
                font.weight: Font.DemiBold
            }

            background: Box {
                radius: Theme.radiusSmall
                border.width: 1
                border.color: Theme.frame
            }
        }
    }
}
