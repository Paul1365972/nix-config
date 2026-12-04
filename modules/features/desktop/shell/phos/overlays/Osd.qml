import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import qs.theme
import qs.services
import qs.components

PanelWindow {
    id: root

    property string icon: "volume_up"
    property real level: 0
    property bool muted: false
    property bool shown: false
    property bool ready: false

    function show(icon: string, level: real, muted: bool): void {
        root.icon = icon;
        root.level = level;
        root.muted = muted;
        shown = true;
        visible = true;
        hideTimer.restart();
    }

    screen: Panels.focusedScreen
    visible: false
    anchors.bottom: true
    margins.bottom: 72
    implicitWidth: 300
    implicitHeight: 56
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "phos-osd"
    mask: Region {}

    Timer {
        interval: 2500
        running: true
        onTriggered: root.ready = true
    }

    Timer {
        id: hideTimer

        interval: 1400
        onTriggered: root.shown = false
    }

    Timer {
        interval: Theme.duration
        running: !root.shown && root.visible
        onTriggered: root.visible = false
    }

    Connections {
        target: Audio.sink?.audio ?? null

        function onVolumeChanged(): void {
            if (root.ready)
                root.show(Audio.icon, Audio.volume, Audio.muted);
        }

        function onMutedChanged(): void {
            if (root.ready)
                root.show(Audio.icon, Audio.volume, Audio.muted);
        }
    }

    Connections {
        target: Audio.source?.audio ?? null

        function onMutedChanged(): void {
            if (root.ready)
                root.show(Audio.microphoneMuted ? "mic_off" : "mic", Audio.microphoneVolume, Audio.microphoneMuted);
        }
    }

    Connections {
        target: Brightness

        function onChangedByUser(): void {
            root.show("brightness_6", Brightness.value, false);
        }
    }

    Box {
        anchors.fill: parent
        radius: height / 2
        color: Theme.panel
        border.width: 1
        border.color: Qt.alpha(Theme.outline, 0.9)
        opacity: root.shown ? 1 : 0
        scale: root.shown ? 1 : 0.9

        Behavior on opacity {
            NumberAnimation {
                duration: Theme.duration
            }
        }
        Behavior on scale {
            NumberAnimation {
                duration: Theme.duration
                easing.type: Easing.OutBack
                easing.overshoot: 2
            }
        }

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 18
            anchors.rightMargin: 20
            spacing: 14

            Icon {
                name: root.icon
                filled: true
                size: 22
                color: root.muted ? Theme.textFaint : Theme.accent
            }

            Box {
                Layout.fillWidth: true
                implicitHeight: 8
                radius: 4
                color: Theme.surfaceHigh

                Box {
                    width: parent.width * Math.min(1, root.level)
                    height: parent.height
                    radius: 4
                    color: root.muted ? Theme.textFaint : Theme.accent

                    Behavior on width {
                        NumberAnimation {
                            duration: Theme.durationFast
                            easing.type: Easing.OutCubic
                        }
                    }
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
