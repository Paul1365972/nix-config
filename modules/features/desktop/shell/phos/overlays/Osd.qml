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
    property string glyph: ""
    property string note: ""
    property real level: 0
    property bool muted: false

    readonly property bool announcing: note !== ""

    function show(icon: string, level: real, muted: bool): void {
        root.note = "";
        root.icon = icon;
        root.level = level;
        root.muted = muted;
        hideTimer.restart();
    }

    function announce(glyph: string, note: string): void {
        root.glyph = glyph;
        root.note = note;
        root.muted = false;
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

    Connections {
        target: InputMode
        function onSwitched(): void { root.announce(InputMode.glyph, InputMode.label); }
    }

    Card {
        anchors.fill: parent
        radius: Theme.look.pills ? Theme.radiusFull : Theme.radiusLarge

        RowLayout {
            anchors { fill: parent; leftMargin: 18; rightMargin: 20 }
            spacing: 14

            Icon {
                visible: !root.announcing
                name: root.icon
                filled: true
                size: 22
                color: root.muted ? Theme.textFaint : Theme.accentInk
            }

            Txt {
                visible: root.announcing
                Layout.preferredWidth: 24
                horizontalAlignment: Text.AlignHCenter
                text: root.glyph
                color: Theme.accentInk
                font.pixelSize: Theme.fontTitle + 2
                font.weight: Font.Bold
            }

            Txt {
                visible: root.announcing
                Layout.fillWidth: true
                text: root.note
                font.weight: Font.Medium
            }

            Box {
                visible: !root.announcing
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
                visible: !root.announcing
                Layout.preferredWidth: 38
                horizontalAlignment: Text.AlignRight
                text: root.muted ? "Off" : `${Math.round(root.level * 100)}`
                font.weight: Font.Medium
            }
        }
    }
}
