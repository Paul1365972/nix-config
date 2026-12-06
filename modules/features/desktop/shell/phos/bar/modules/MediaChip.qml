import QtQuick
import QtQuick.Layouts
import qs.theme
import qs.services
import qs.components
import ".."

BarModule {
    id: root

    property real maxWidth: 200

    panelName: "media"
    acceptedButtons: Qt.LeftButton | Qt.MiddleButton
    visible: Media.active

    readonly property string trackLabel: [Media.player?.trackTitle, Media.player?.trackArtist].filter(Boolean).join(" · ")
    readonly property color fgColor: highlighted ? Theme.accentText : Theme.barText
    readonly property color accentColor: highlighted ? Theme.accentText : Theme.accent

    implicitWidth: visible ? Math.min(maxWidth, Math.max(96, row.implicitWidth + 18)) : 0

    onClicked: mouse => {
        if (!interactive)
            return;
        if (mouse.button === Qt.MiddleButton) {
            Media.player?.togglePlaying();
        } else {
            if (registerAnchor)
                registerAnchor("media", root);
            Shell.toggle("media", screen);
        }
    }

    RowLayout {
        id: row
        anchors { fill: parent; leftMargin: 9; rightMargin: 9 }
        spacing: 6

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
            visible: root.containsMouse && root.interactive && root.width > 135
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
