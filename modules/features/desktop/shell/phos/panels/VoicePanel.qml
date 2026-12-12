pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import qs.theme
import qs.services
import qs.components

Popout {
    id: root

    readonly property int rowHeight: 44
    readonly property bool speaking: Voice.selfEntry?.speaking ?? false

    name: "voice"

    RowLayout {
        id: header

        visible: Voice.inCall
        width: parent.width
        spacing: 12

        Avatar {
            size: 40
            source: Voice.guildIcon
            fallbackText: Voice.guildName || Voice.channel
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 1

            Txt {
                Layout.fillWidth: true
                text: Voice.channel || "Voice channel"
                font.pixelSize: Theme.fontTitle + 2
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
            readonly property var entry: Voice.others[index] ?? ({})

            width: ListView.view.width
            height: root.rowHeight
            spacing: 12

            Avatar {
                Layout.leftMargin: ringReach
                size: 30
                source: row.entry.avatar ?? ""
                fallbackText: row.entry.name ?? ""
                speaking: Boolean(row.entry.speaking)
                ringEmerges: true
            }

            Txt {
                Layout.fillWidth: true
                text: row.entry.name ?? ""
                font.weight: Font.Medium
            }

            Txt {
                Layout.rightMargin: 8
                text: row.entry.deafened ? "Deafened" : row.entry.muted ? "Muted" : row.entry.speaking ? "Speaking" : ""
                color: row.entry.speaking ? Theme.accentInk : Theme.textMuted
                font.pixelSize: Theme.fontSmall
            }
        }
    }

    Txt {
        visible: Voice.inCall && Voice.others.length === 0
        width: parent.width
        text: Voice.selfEntry ? "You’re the only one here." : "Waiting for participants…"
        color: Theme.textMuted
    }

    Box {
        id: footer

        visible: Voice.inCall
        width: parent.width
        height: 58
        color: Theme.surfaceHigh
        radius: Theme.radius

        RowLayout {
            anchors { fill: parent; leftMargin: 14; rightMargin: 8 }
            spacing: 10

            Avatar {
                size: 32
                source: Voice.selfEntry?.avatar ?? ""
                fallbackText: Voice.selfEntry?.name ?? "You"
                speaking: root.speaking
                ringEmerges: true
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
                    color: Voice.deafened || Voice.muted ? Theme.error : root.speaking ? Theme.accentInk : Theme.textMuted
                    font.pixelSize: Theme.fontSmall
                }
            }

            VoiceButton {
                label: Voice.muted ? "Unmute" : "Mute"
                icon: Voice.muted ? "mic_off" : "mic"
                highlighted: Voice.muted
                onClicked: Voice.toggleMute()
            }

            VoiceButton {
                label: Voice.deafened ? "Undeafen" : "Deafen"
                icon: Voice.deafened ? "headset_off" : "headset_mic"
                highlighted: Voice.deafened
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
        required property string label

        implicitWidth: 38
        implicitHeight: 38
        radius: Theme.radiusSmall
        restColor: Theme.surface
        Accessible.role: Accessible.Button
        Accessible.name: label
        Accessible.onPressAction: clicked(null)
        ToolTip.visible: containsMouse
        ToolTip.text: label
    }
}
