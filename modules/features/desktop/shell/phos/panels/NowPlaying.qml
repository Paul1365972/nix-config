pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import Quickshell
import Quickshell.Widgets
import qs.services
import qs.theme
import qs.components
import qs.desktop

ClippingRectangle {
    id: root

    readonly property var player: Media.player
    readonly property string treatment: Theme.look.artwork
    readonly property bool printed: treatment === "print"
    readonly property bool scope: treatment === "scope"
    readonly property bool sleeve: treatment === "sleeve"
    readonly property color ink: {
        if (!scope && !printed && art.status === Image.Ready) {
            for (const swatch of colors.colors) {
                if (swatch.hslSaturation > 0.24)
                    return Qt.hsla(swatch.hslHue, Math.max(0.52, swatch.hslSaturation), Theme.light ? 0.35 : 0.72, 1);
            }
        }
        return Theme.accentInk;
    }

    implicitHeight: sleeve ? 174 : scope ? 134 : 148
    radius: Theme.radius
    color: Theme.surfaceHigh
    border.width: printed ? Theme.borderWidth : 0
    border.color: Theme.frame

    ColorQuantizer {
        id: colors
        source: root.scope || root.printed || art.status !== Image.Ready ? "" : art.source
        depth: 3
        rescaleSize: 64
    }

    Rectangle {
        anchors.fill: parent
        anchors.margins: root.border.width
        radius: root.radius - root.border.width
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0; color: Qt.alpha(root.ink, root.printed ? 0.38 : 0.24) }
            GradientStop { position: 1; color: Qt.alpha(root.ink, 0) }
        }
    }

    Visualizer {
        anchors { left: info.left; right: info.right; bottom: parent.bottom; bottomMargin: root.border.width }
        height: 34
        barCount: 40
        calm: root.sleeve
        animated: (root.player?.isPlaying ?? false) && !Theme.reducedMotion
        tint: root.ink
        opacity: 0.75
    }

    Rectangle {
        id: mount
        anchors { left: parent.left; leftMargin: root.sleeve ? 0 : 14; verticalCenter: parent.verticalCenter }
        height: root.sleeve ? parent.height : parent.height - 28
        width: root.sleeve ? 132 : height
        radius: root.sleeve ? 0 : Theme.radiusSmall
        color: root.printed ? Theme.frame : Theme.background

        ClippingRectangle {
            anchors.fill: parent
            anchors.margins: root.printed ? 2 : 0
            radius: parent.radius
            color: Theme.surface

            Image {
                id: art
                anchors.fill: parent
                source: root.player?.trackArtUrl ?? ""
                sourceSize: Qt.size(420, 420)
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
                layer.enabled: root.scope
                layer.effect: MultiEffect { saturation: -1 }
                opacity: status === Image.Ready ? 1 : 0
                Behavior on opacity { NumberAnimation { duration: Theme.duration } }
            }

            Icon {
                anchors.centerIn: parent
                visible: art.status !== Image.Ready
                name: "graphic_eq"
                color: root.ink
                size: 50
            }

        }
    }

    ColumnLayout {
        id: info
        anchors { left: mount.right; leftMargin: 16; right: parent.right; rightMargin: 14; verticalCenter: parent.verticalCenter; verticalCenterOffset: -7 }
        spacing: 3

        Clickable {
            Layout.fillWidth: true
            implicitHeight: 26
            enabled: Media.players.length > 1
            keyboard: true
            Accessible.name: "Switch player"
            onClicked: Media.cycle()

            RowLayout {
                anchors.fill: parent
                spacing: 5
                Icon { name: Media.players.length > 1 ? "swap_horiz" : "music_note"; size: 15; color: root.ink }
                Txt {
                    Layout.fillWidth: true
                    text: root.player?.identity ?? ""
                    font.pixelSize: Theme.fontSmall
                    font.weight: Font.DemiBold
                    color: root.ink
                }
            }
        }

        Txt {
            Layout.fillWidth: true
            text: root.player?.trackTitle || "Unknown track"
            font.family: Theme.displayFamily
            font.pixelSize: root.sleeve ? 24 : root.scope ? 18 : 20
            font.weight: root.printed ? Font.ExtraBold : root.sleeve ? Font.Normal : Font.DemiBold
            maximumLineCount: root.scope ? 1 : 2
            wrapMode: Text.Wrap
        }

        Txt {
            Layout.fillWidth: true
            text: [root.player?.trackArtist, root.player?.trackAlbum].filter(Boolean).join("  ·  ")
            color: Theme.textMuted
        }
    }
}
