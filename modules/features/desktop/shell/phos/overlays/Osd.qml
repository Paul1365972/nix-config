import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import qs.theme
import qs.services
import qs.components

PanelWindow {
    id: root

    property string icon: "volume_up"
    property real level: 0
    property bool muted: false

    function show(icon: string, level: real, muted: bool): void {
        root.icon = icon;
        root.level = level;
        root.muted = muted;
        hideTimer.restart();
    }

    function showVolume(): void {
        if (!startup.running)
            show(Audio.icon, Audio.volume, Audio.muted);
    }

    screen: Shell.focusedScreen
    visible: hideTimer.running
    anchors.bottom: true
    margins.bottom: 72
    implicitWidth: 300
    implicitHeight: 56
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "phos-osd"
    mask: Region {}

    Timer { id: startup; interval: 2500; running: true }
    Timer { id: hideTimer; interval: 1400 }

    Connections {
        target: Audio.sink?.audio ?? null
        function onVolumeChanged(): void { root.showVolume(); }
        function onMutedChanged(): void { root.showVolume(); }
    }

    Connections {
        target: Audio.source?.audio ?? null
        function onMutedChanged(): void {
            if (!startup.running)
                root.show(Audio.microphoneMuted ? "mic_off" : "mic", Audio.microphoneVolume, Audio.microphoneMuted);
        }
    }

    Connections {
        target: Brightness
        function onChangedByUser(level: real): void { root.show("brightness_6", level, false); }
    }

    Card {
        anchors.fill: parent
        radius: Theme.look.pills ? Theme.radiusFull : Theme.radiusLarge

        RowLayout {
            anchors { fill: parent; leftMargin: 18; rightMargin: 20 }
            spacing: 14

            Icon {
                name: root.icon
                filled: true
                size: 22
                color: root.muted ? Theme.textFaint : Theme.accentInk
            }

            Box {
                Layout.fillWidth: true
                implicitHeight: 8
                radius: Theme.radiusFull
                color: Theme.surfaceHigh

                Box {
                    width: parent.width * Math.min(1, root.level)
                    height: parent.height
                    radius: Theme.radiusFull
                    color: root.muted ? Theme.textFaint : Theme.accent

                    Behavior on width { NumberAnimation { duration: Theme.durationFast; easing.type: Easing.OutCubic } }
                }
            }

            Txt {
                Layout.preferredWidth: 38
                horizontalAlignment: Text.AlignRight
                text: root.muted ? "Off" : `${Math.round(root.level * 100)}`
                font.weight: Font.Medium
            }
        }
    }
}
