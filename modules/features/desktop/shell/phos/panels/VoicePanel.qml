pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import qs.theme
import qs.services
import qs.components

Popout {
    id: root

    readonly property var selfEntry: Voice.participants.find(entry => entry.self) ?? null
    readonly property int rowHeight: 46
    readonly property int visibleRows: 5

    name: "voice"
    cardWidth: 380

    Plate {
        id: plate
        visible: Voice.inCall
        width: parent.width
        title: "Voice connected"
        subtitle: Voice.guildName

        RowLayout {
            Layout.fillWidth: true
            spacing: 12

            Avatar {
                size: 46
                source: Voice.guildIcon || (root.selfEntry?.avatar ?? "")
                fallbackText: Voice.guildName || Voice.channel
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 0

                Txt {
                    Layout.fillWidth: true
                    text: Voice.channel || "Voice channel"
                    color: plate.ink
                    font.pixelSize: Theme.fontTitle + 1
                    font.weight: Font.Bold
                }

                Txt {
                    Layout.fillWidth: true
                    text: Voice.deafened ? "You are deafened" : Voice.muted ? "You are muted" : "Your mic is live"
                    color: plate.inkMuted
                    font.pixelSize: Theme.fontSmall
                }
            }

            Stamp {
                Layout.rightMargin: 4
                text: `${Voice.count} in call`
            }
        }
    }

    SectionTag {
        visible: Voice.inCall
        width: parent.width
        text: "In the room"
        detail: Voice.count > root.visibleRows ? `Scroll for all ${Voice.count}` : ""
    }

    ListView {
        visible: Voice.inCall
        width: parent.width
        height: Math.min(Voice.count, root.visibleRows) * root.rowHeight
        clip: true
        interactive: Voice.count > root.visibleRows
        boundsBehavior: Flickable.StopAtBounds
        model: Voice.count

        delegate: Item {
            id: row

            required property int index
            readonly property var entry: Voice.participants[index] ?? ({})
            readonly property string stateText: entry.deafened ? "Deafened" : entry.muted ? "Muted" : entry.speaking ? "Speaking" : "Listening"

            width: ListView.view.width
            height: root.rowHeight

            RowLayout {
                anchors { fill: parent; leftMargin: 4; rightMargin: 8 }
                spacing: 10

                Avatar {
                    size: 34
                    source: row.entry.avatar ?? ""
                    fallbackText: row.entry.name ?? ""
                    speaking: Boolean(row.entry.speaking)
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 0

                    Txt {
                        Layout.fillWidth: true
                        text: row.entry.self ? `${row.entry.name} (you)` : (row.entry.name ?? "")
                        font.weight: Font.DemiBold
                    }

                    Txt {
                        Layout.fillWidth: true
                        text: row.stateText
                        color: row.entry.speaking && !row.entry.muted ? Theme.accentInk : Theme.textFaint
                        font.pixelSize: Theme.fontSmall
                    }
                }

                Icon {
                    visible: Boolean(row.entry.muted || row.entry.deafened)
                    name: row.entry.deafened ? "headset_off" : "mic_off"
                    size: 18
                    color: row.entry.deafened ? Theme.error : Theme.warning
                }
            }
        }
    }

    RowLayout {
        visible: Voice.inCall
        width: parent.width
        spacing: 10

        ActionButton {
            icon: Voice.muted ? "mic_off" : "mic"
            label: Voice.muted ? "Unmute" : "Mute"
            highlighted: Voice.muted
            onClicked: Voice.toggleMute()
        }

        ActionButton {
            icon: Voice.deafened ? "headset_off" : "headset_mic"
            label: Voice.deafened ? "Undeafen" : "Deafen"
            highlighted: Voice.deafened
            onClicked: Voice.toggleDeafen()
        }
    }

    Txt {
        visible: Voice.inCall
        width: parent.width
        horizontalAlignment: Text.AlignHCenter
        text: "Middle-click the bar chip to mute, right-click to deafen"
        color: Theme.textFaint
        font.pixelSize: Theme.fontSmall
    }

    ColumnLayout {
        visible: !Voice.inCall
        width: parent.width
        spacing: 4

        Icon {
            Layout.alignment: Qt.AlignHCenter
            Layout.topMargin: 14
            name: "headset_off"
            size: 40
            color: Theme.textFaint
        }

        Txt {
            Layout.fillWidth: true
            horizontalAlignment: Text.AlignHCenter
            text: "Not in a voice channel"
            font.pixelSize: Theme.fontTitle
            font.weight: Font.DemiBold
        }

        Txt {
            Layout.fillWidth: true
            Layout.bottomMargin: 14
            horizontalAlignment: Text.AlignHCenter
            text: "Join a call in Discord and it shows up here."
            color: Theme.textMuted
            font.pixelSize: Theme.fontSmall
        }
    }

    component ActionButton: Clickable {
        id: button

        property string icon
        property string label
        readonly property color ink: highlighted ? Theme.accentText : Theme.text

        Layout.fillWidth: true
        Layout.preferredWidth: 1
        implicitHeight: 42
        radius: Theme.radius
        restColor: Theme.surfaceHigh
        showBorder: Theme.borderWidth > 1
        tactileShadow: Theme.hardShadow > 0

        RowLayout {
            anchors.centerIn: parent
            spacing: 8

            Icon {
                name: button.icon
                size: 20
                filled: true
                color: button.ink
            }

            Txt {
                text: button.label
                color: button.ink
                font.weight: Font.DemiBold
            }
        }
    }
}
