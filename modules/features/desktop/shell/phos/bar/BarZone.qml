pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.theme
import qs.services
import "modules"

RowLayout {
    id: root

    required property ShellScreen screen
    required property var barWindow
    property var moduleIds: []
    property var registerAnchor: null
    property bool preview: false
    property bool reverse: false
    property real maxVolatileWidth: 200

    readonly property real rigidWidth: {
        let total = 0;
        for (let index = 0; index < slots.count; index++) {
            const slot = slots.itemAt(index);
            if (slot && slot.modelData !== "title" && slot.modelData !== "media")
                total += slot.width + spacing;
        }
        return total;
    }

    readonly property var visibleIds: {
        const list = (moduleIds ?? []).filter(id => !Settings.isBarModuleHidden(id));
        return reverse ? list.slice().reverse() : list;
    }

    spacing: Theme.rice.barShell === "pills" ? 6 : 4

    Repeater {
        id: slots
        model: root.visibleIds

        Loader {
            id: slot
            required property string modelData
            Layout.alignment: Qt.AlignVCenter
            sourceComponent: {
                switch (modelData) {
                case "launcher": return launcherComp;
                case "hub": return hubComp;
                case "workspaces": return workspacesComp;
                case "workspaceLabel": return wsLabelComp;
                case "title": return titleComp;
                case "voice": return voiceComp;
                case "clock": return clockComp;
                case "weather": return weatherComp;
                case "media": return mediaComp;
                case "tray": return trayComp;
                case "status": return statusComp;
                case "battery": return batteryComp;
                case "metrics": return metricsComp;
                case "power": return powerComp;
                default: return null;
                }
            }
        }
    }

    Component {
        id: launcherComp
        IconChip {
            screen: root.screen
            panelName: "launcher"
            icon: "apps"
            chipFill: Theme.rice.comicChips ? Theme.secondary : "transparent"
            chipBorder: Theme.rice.comicChips
            inkOverride: Theme.rice.comicChips ? Theme.frame : ""
            interactive: !root.preview
            registerAnchor: root.registerAnchor
        }
    }

    Component {
        id: hubComp
        IconChip {
            screen: root.screen
            panelName: "bento"
            icon: "dashboard"
            label: Theme.rice.comicChips ? "Hub" : ""
            chipFill: Theme.rice.comicChips ? Theme.accent : "transparent"
            chipBorder: Theme.rice.comicChips
            inkOverride: Theme.rice.comicChips ? Theme.accentText : ""
            interactive: !root.preview
            registerAnchor: root.registerAnchor
        }
    }

    Component {
        id: powerComp
        IconChip {
            screen: root.screen
            panelName: "session"
            icon: "power_settings_new"
            chipFill: Theme.rice.comicChips ? Theme.powerTint : "transparent"
            chipBorder: Theme.rice.comicChips
            inkOverride: Theme.rice.comicChips ? Theme.frame : ""
            interactive: !root.preview
            registerAnchor: root.registerAnchor
        }
    }

    Component {
        id: workspacesComp
        BarModule {
            screen: root.screen
            interactive: false
            implicitWidth: ws.implicitWidth + (pillFrame ? 16 : 6)
            Workspaces {
                id: ws
                anchors.centerIn: parent
                screen: root.screen
            }
        }
    }

    Component {
        id: wsLabelComp
        WorkspaceLabel { screen: root.screen; interactive: !root.preview }
    }

    Component {
        id: titleComp
        Title { screen: root.screen; maxWidth: root.maxVolatileWidth }
    }

    Component {
        id: voiceComp
        VoiceChip { screen: root.screen; interactive: !root.preview; registerAnchor: root.registerAnchor }
    }

    Component {
        id: clockComp
        ClockChip { screen: root.screen; interactive: !root.preview; registerAnchor: root.registerAnchor }
    }

    Component {
        id: weatherComp
        WeatherChip { screen: root.screen; interactive: !root.preview; registerAnchor: root.registerAnchor }
    }

    Component {
        id: mediaComp
        MediaChip { screen: root.screen; maxWidth: root.maxVolatileWidth; interactive: !root.preview; registerAnchor: root.registerAnchor }
    }

    Component {
        id: trayComp
        TrayChip { barWindow: root.barWindow; interactive: !root.preview }
    }

    Component {
        id: statusComp
        StatusChip { screen: root.screen; interactive: !root.preview; registerAnchor: root.registerAnchor }
    }

    Component {
        id: batteryComp
        BatteryChip { screen: root.screen; interactive: !root.preview; registerAnchor: root.registerAnchor }
    }

    Component {
        id: metricsComp
        MetricsChip {}
    }
}
