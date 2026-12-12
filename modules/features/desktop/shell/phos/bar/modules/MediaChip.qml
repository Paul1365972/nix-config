import QtQuick
import QtQuick.Layouts
import qs.theme
import qs.services
import qs.components
import ".."

BarModule {
    id: root

    idle: !Media.active
    idleReason: "Appears while media plays or is paused"
    opacity: !idle && slot.elasticWidth < 48 ? 0 : 1
    acceptedButtons: Qt.LeftButton | Qt.MiddleButton

    readonly property string trackLabel: [Media.player?.trackTitle, Media.player?.trackArtist].filter(Boolean).join(" · ")
    readonly property color fgColor: highlighted ? Theme.accentText : Theme.barText
    readonly property color accentColor: highlighted ? Theme.accentText : Theme.accent

    implicitWidth: Math.min(slot.elasticWidth, Math.max(96, row.implicitWidth + padding * 2))

    onClicked: mouse => {
        if (mouse.button === Qt.MiddleButton)
            Media.player?.togglePlaying();
    }

    RowLayout {
        id: row
        anchors { fill: parent; leftMargin: root.padding; rightMargin: root.padding }
        spacing: 6
        clip: true

        Icon {
            name: Media.player?.isPlaying ? "graphic_eq" : "pause"
            size: 16
            color: root.accentColor
        }

        Txt {
            Layout.fillWidth: true
            text: root.trackLabel
            font.pixelSize: Theme.fontSmall + 1
            font.weight: Font.Medium
            color: root.fgColor
        }

        Row {
            visible: root.containsMouse && root.interactive && root.slot.elasticWidth > 135
            spacing: 2

            IconButton {
                implicitWidth: 20
                implicitHeight: 20
                icon: "skip_previous"
                iconSize: 14
                iconColor: root.fgColor
                onClicked: Media.player?.previous()
            }

            IconButton {
                implicitWidth: 20
                implicitHeight: 20
                icon: Media.player?.isPlaying ? "pause" : "play_arrow"
                iconSize: 15
                iconColor: root.accentColor
                onClicked: Media.player?.togglePlaying()
            }

            IconButton {
                implicitWidth: 20
                implicitHeight: 20
                icon: "skip_next"
                iconSize: 14
                iconColor: root.fgColor
                onClicked: Media.player?.next()
            }
        }
    }
}
