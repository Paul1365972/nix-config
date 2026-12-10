import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland

PanelWindow {
    anchors.bottom: true
    margins.bottom: 72
    implicitWidth: 360
    implicitHeight: 56
    visible: shown.running
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    mask: Region {}
    WlrLayershell.namespace: "darkness-volume"
    WlrLayershell.layer: WlrLayer.Overlay

    Timer {
        id: shown

        interval: 1500
    }

    Connections {
        target: Sound.audio

        function onVolumeChanged(): void {
            shown.restart();
        }

        function onMutedChanged(): void {
            shown.restart();
        }
    }

    Rectangle {
        anchors.fill: parent
        radius: 12
        color: Theme.deep

        RowLayout {
            anchors { fill: parent; leftMargin: 18; rightMargin: 18 }
            spacing: 14

            Icon {
                text: Sound.icon
            }

            Meter {
                Layout.fillWidth: true
            }

            Label {
                Layout.preferredWidth: 62
                horizontalAlignment: Text.AlignRight
                text: Sound.percent
            }
        }
    }
}
