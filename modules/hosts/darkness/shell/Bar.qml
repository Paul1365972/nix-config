pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.Pipewire
import Quickshell.Wayland

PanelWindow {
    id: root

    readonly property PwNodeAudio audio: Pipewire.defaultAudioSink?.audio ?? null

    function setVolume(volume: real): void {
        root.audio.muted = false;
        root.audio.volume = Math.max(0, Math.min(1, volume));
    }

    anchors { bottom: true; left: true; right: true }
    implicitHeight: 40
    color: Theme.deep
    WlrLayershell.namespace: "darkness-bar"
    WlrLayershell.layer: Desk.homeActive ? WlrLayer.Overlay : WlrLayer.Top

    PwObjectTracker {
        objects: [Pipewire.defaultAudioSink]
    }

    SystemClock {
        id: clock

        precision: SystemClock.Minutes
    }

    RowLayout {
        anchors { fill: parent; leftMargin: 4; rightMargin: 12 }
        spacing: 4

        BarButton {
            icon: "home"
            label: "Start"
            selected: Desk.homeActive
            onClicked: Desk.toggleHome()
        }

        Repeater {
            model: ToplevelManager.toplevels

            BarButton {
                required property Toplevel modelData

                Layout.fillWidth: true
                Layout.maximumWidth: 280
                label: modelData?.title ?? ""
                selected: (modelData?.activated ?? false) && !Desk.homeActive
                closable: true
                onClicked: Desk.show(modelData)
                onClosed: modelData.close()
            }
        }

        Item {
            Layout.fillWidth: true
        }

        BarButton {
            visible: root.audio !== null
            icon: root.audio?.muted ? "volume_off" : "volume_up"
            onClicked: root.audio.muted = !root.audio.muted
        }

        Item {
            id: slider

            visible: root.audio !== null
            implicitWidth: 180
            implicitHeight: 32

            Rectangle {
                id: track

                anchors.verticalCenter: parent.verticalCenter
                width: parent.width
                height: 10
                radius: 5
                color: Theme.raised

                Rectangle {
                    width: (root.audio?.volume ?? 0) * parent.width
                    height: parent.height
                    radius: parent.radius
                    color: root.audio?.muted ? Theme.muted : Theme.gold
                }
            }

            MouseArea {
                anchors.fill: parent
                onPressed: mouse => root.setVolume(mouse.x / width)
                onPositionChanged: mouse => root.setVolume(mouse.x / width)
                onWheel: wheel => root.setVolume(root.audio.volume + Math.sign(wheel.angleDelta.y) * 0.05)
            }
        }

        Label {
            Layout.leftMargin: 10
            text: Qt.formatTime(clock.date, "HH:mm")
            font.pixelSize: 19
        }
    }
}
