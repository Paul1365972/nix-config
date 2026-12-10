pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland

PanelWindow {
    id: root

    anchors { bottom: true; left: true; right: true }
    implicitHeight: 40
    color: Theme.deep
    WlrLayershell.namespace: "darkness-bar"
    WlrLayershell.layer: Desk.homeActive ? WlrLayer.Overlay : WlrLayer.Top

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
            visible: Sound.audio !== null
            icon: Sound.icon
            onClicked: Sound.toggleMuted()
        }

        Item {
            visible: Sound.audio !== null
            implicitWidth: 180
            implicitHeight: 32

            Meter {
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width
            }

            MouseArea {
                anchors.fill: parent
                onPressed: mouse => Sound.setVolume(mouse.x / width)
                onPositionChanged: mouse => Sound.setVolume(mouse.x / width)
                onWheel: wheel => Sound.setVolume(Sound.volume + Math.sign(wheel.angleDelta.y) * 0.05)
            }
        }

        Label {
            visible: Sound.audio !== null
            Layout.preferredWidth: 50
            horizontalAlignment: Text.AlignRight
            text: Sound.percent
            font.pixelSize: 17
        }

        Label {
            Layout.leftMargin: 10
            text: Qt.formatTime(clock.date, "HH:mm")
            font.pixelSize: 19
        }
    }
}
