import QtQuick
import QtQuick.Layouts
import Quickshell.Services.Mpris
import qs.theme
import qs.services
import qs.components

Clickable {
    id: root

    readonly property MprisPlayer player: Media.player

    visible: Media.active
    implicitWidth: Math.min(row.implicitWidth + 20, 300)
    implicitHeight: 30
    restColor: Qt.alpha(Theme.surfaceHigh, 0.7)

    RowLayout {
        id: row

        anchors.fill: parent
        anchors.leftMargin: 10
        anchors.rightMargin: 10
        spacing: 7

        Icon {
            name: root.player?.isPlaying ? "graphic_eq" : "pause"
            size: 17
            color: Theme.accent
        }

        Txt {
            Layout.fillWidth: true
            Layout.maximumWidth: 240
            text: [root.player?.trackTitle, root.player?.trackArtist].filter(part => part).join("  ·  ")
            font.pixelSize: Theme.fontSmall + 1
        }
    }
}
