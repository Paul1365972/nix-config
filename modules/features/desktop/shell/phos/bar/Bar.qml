import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import qs.theme
import qs.services
import qs.components
import qs.panels

PanelWindow {
    id: bar

    required property ShellScreen modelData

    screen: modelData
    anchors {
        top: true
        left: true
        right: true
    }
    implicitHeight: Theme.barHeight
    exclusiveZone: Theme.barHeight
    color: "transparent"
    WlrLayershell.namespace: "phos-bar"
    WlrLayershell.layer: WlrLayer.Top

    Box {
        anchors.fill: parent
        radius: 0
        color: Theme.panel
    }

    Rectangle {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        height: 1
        color: Qt.alpha(Theme.outline, 0.6)
    }

    RowLayout {
        anchors.left: parent.left
        anchors.leftMargin: 6
        anchors.verticalCenter: parent.verticalCenter
        spacing: 6

        IconButton {
            icon: "apps"
            filled: Panels.overlay === "launcher"
            highlighted: Panels.overlay === "launcher"
            onClicked: Panels.toggleOverlay("launcher")
        }

        Workspaces {
            screen: bar.screen
        }

        ActiveWindow {
            Layout.maximumWidth: 380
            screen: bar.screen
        }
    }

    NowPlaying {
        id: nowPlaying

        anchors.right: clock.left
        anchors.rightMargin: 6
        anchors.verticalCenter: parent.verticalCenter
        onClicked: mouse => {
            if (mouse.button === Qt.MiddleButton)
                Media.player?.togglePlaying();
            else
                Panels.togglePopout("media", bar.screen.name);
        }
    }

    Clock {
        id: clock

        anchors.centerIn: parent
        highlighted: Panels.popout === "calendar" && Panels.popoutScreen === bar.screen.name
        onClicked: Panels.togglePopout("calendar", bar.screen.name)
    }

    RowLayout {
        anchors.right: parent.right
        anchors.rightMargin: 6
        anchors.verticalCenter: parent.verticalCenter
        spacing: 4

        Tray {
            window: bar
        }

        Status {
            id: status

            highlighted: Panels.popout === "settings" && Panels.popoutScreen === bar.screen.name
            onClicked: Panels.togglePopout("settings", bar.screen.name)
        }

        IconButton {
            icon: "power_settings_new"
            iconSize: 19
            onClicked: Panels.toggleOverlay("session")
        }
    }

    QuickSettings {
        anchorItem: status
        barWindow: bar
    }

    CalendarPanel {
        anchorItem: clock
        barWindow: bar
    }

    MediaPanel {
        anchorItem: clock
        barWindow: bar
    }

    IdleInhibitor {
        window: bar
        enabled: Panels.caffeine
    }
}
