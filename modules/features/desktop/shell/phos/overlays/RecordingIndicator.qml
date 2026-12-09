import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import qs.theme
import qs.services
import qs.components

PanelWindow {
    id: root

    readonly property int shadowMargin: Theme.hardShadow + 4
    readonly property ShellScreen recorded: Capture.screen ?? Shell.focusedScreen

    screen: recorded
    visible: Capture.recording && !Bars.displays("activity", recorded)
    anchors {
        top: !Theme.barBottom
        bottom: Theme.barBottom
        right: true
    }
    margins {
        top: 10
        bottom: 10
        right: 12
    }
    implicitWidth: pill.width + shadowMargin
    implicitHeight: pill.height + shadowMargin
    color: "transparent"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "phos-recording"

    Card {
        id: pill
        width: row.implicitWidth + 28
        height: 38
        radius: Theme.look.pills ? Theme.radiusFull : Theme.radius

        Clickable {
            anchors.fill: parent
            radius: pill.radius
            onClicked: Capture.stop()
        }

        RowLayout {
            id: row
            anchors.centerIn: parent
            spacing: 9

            Rectangle {
                implicitWidth: 10
                implicitHeight: 10
                radius: 5
                color: Theme.error
                opacity: Capture.elapsedSeconds % 2 === 0 ? 1 : 0.35
            }

            Readout {
                text: Capture.elapsedText
                font.pixelSize: Theme.fontBody
            }

            Icon {
                visible: Capture.audio !== "none"
                name: Capture.audioSources[Capture.audio].icon
                size: 16
                color: Theme.textMuted
            }

            Icon {
                name: "stop_circle"
                size: 20
                filled: true
                color: Theme.error
            }
        }
    }
}
