pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Bluetooth
import Quickshell.Hyprland
import Quickshell.Services.SystemTray
import Quickshell.Services.UPower
import Quickshell.Wayland
import Quickshell.Widgets
import qs.theme
import qs.services
import qs.components
import qs.panels

PanelWindow {
    id: bar

    readonly property bool isCapsule: Theme.rice.barLayout === "capsule"
    readonly property bool isComic: Theme.rice.barLayout === "comic"
    readonly property bool isTactical: Theme.rice.barLayout === "tactical"

    readonly property HyprlandToplevel activeToplevel: {
        const active = Hyprland.activeToplevel;
        return active && active.workspace?.id === Hyprland.monitorFor(bar.screen)?.activeWorkspace?.id ? active : null;
    }
    readonly property string activeAppId: activeToplevel?.wayland?.appId ?? ""
    readonly property DesktopEntry activeEntry: activeAppId ? DesktopEntries.heuristicLookup(activeAppId) : null
    readonly property UPowerDevice battery: UPower.displayDevice
    readonly property real batteryLevel: battery?.percentage ?? 0
    readonly property bool batteryCharging: battery?.state === UPowerDeviceState.Charging || battery?.state === UPowerDeviceState.FullyCharged
    readonly property int shadowPad: Theme.rice.barFloating && Theme.hardShadow > 0 ? 4 : 0

    anchors { top: !Theme.rice.barBottom; bottom: Theme.rice.barBottom; left: true; right: true }
    implicitHeight: Theme.barHeight + Theme.barInset + shadowPad
    exclusiveZone: implicitHeight
    color: "transparent"
    WlrLayershell.namespace: "phos-bar"
    WlrLayershell.layer: WlrLayer.Top

    Rectangle {
        anchors.fill: parent
        visible: !Theme.rice.barFloating
        color: Theme.barSurface
    }

    Item {
        id: strip

        anchors {
            fill: parent
            leftMargin: Theme.barInset + 6
            rightMargin: Theme.barInset + 6
            topMargin: Theme.rice.barBottom ? 0 : Theme.barInset
            bottomMargin: Theme.rice.barBottom ? Theme.barInset + bar.shadowPad : bar.shadowPad
        }
    }

    Island {
        id: capsuleIsland
        visible: bar.isCapsule
        anchors.centerIn: strip

        IconButton {
            implicitWidth: 28
            implicitHeight: 28
            icon: "apps"
            iconColor: highlighted ? Theme.accentText : Theme.barText
            filled: highlighted
            highlighted: Shell.active === "launcher" && Shell.screen === bar.screen
            onClicked: Shell.toggle("launcher", bar.screen)
        }

        IconButton {
            implicitWidth: 28
            implicitHeight: 28
            icon: "dashboard"
            iconSize: 18
            iconColor: highlighted ? Theme.accentText : Theme.barText
            filled: highlighted
            highlighted: Shell.active === "bento" && Shell.screen === bar.screen
            onClicked: Shell.toggle("bento", bar.screen)
        }

        Workspaces { screen: bar.screen }

        Divider {}

        Clickable {
            id: capsuleClock
            implicitWidth: capClockRow.implicitWidth + 18
            implicitHeight: 28
            highlightColor: Theme.accent
            highlighted: Shell.active === "calendar" && Shell.screen === bar.screen
            onClicked: Shell.toggle("calendar", bar.screen)

            RowLayout {
                id: capClockRow
                anchors.centerIn: parent
                spacing: 8

                Txt {
                    text: Qt.formatDateTime(Shell.now, "HH:mm")
                    font.weight: Font.Bold
                    color: capsuleClock.highlighted ? Theme.accentText : Theme.barText
                }

                Txt {
                    text: Shell.now.toLocaleDateString(Qt.locale(), "ddd d. MMM")
                    font.pixelSize: Theme.fontSmall + 1
                    color: capsuleClock.highlighted ? Theme.accentText : Theme.barMuted
                }

                RowLayout {
                    visible: Weather.ready
                    spacing: 4

                    Icon {
                        name: Weather.icon
                        size: 16
                        color: capsuleClock.highlighted ? Theme.accentText : Theme.accent
                    }

                    Txt {
                        text: `${Math.round(Weather.temperature)}°`
                        font.pixelSize: Theme.fontSmall + 1
                        color: capsuleClock.highlighted ? Theme.accentText : Theme.barMuted
                    }
                }
            }
        }

        Divider { visible: Media.active }

        Clickable {
            id: capsuleMedia
            visible: Media.active
            acceptedButtons: Qt.LeftButton | Qt.MiddleButton
            implicitWidth: Math.min(capMediaRow.implicitWidth + 16, 200)
            implicitHeight: 28
            onClicked: mouse => mouse.button === Qt.MiddleButton ? Media.player?.togglePlaying() : Shell.toggle("media", bar.screen)

            RowLayout {
                id: capMediaRow
                anchors { fill: parent; leftMargin: 8; rightMargin: 8 }
                spacing: 6

                Icon { name: Media.player?.isPlaying ? "graphic_eq" : "pause"; size: 16; color: Theme.accent }
                Txt {
                    Layout.fillWidth: true
                    text: Media.player?.trackTitle ?? ""
                    font.pixelSize: Theme.fontSmall + 1
                    color: Theme.barText
                }
            }
        }

        Divider {}

        TrayRow {}

        StatusTrigger { id: capsuleStatus }

        IconButton {
            implicitWidth: 28
            implicitHeight: 28
            icon: "power_settings_new"
            iconSize: 18
            iconColor: Theme.barText
            onClicked: Shell.toggle("session", bar.screen)
        }
    }

    Island {
        visible: !bar.isCapsule
        anchors { left: strip.left; verticalCenter: strip.verticalCenter }

        IconButton {
            implicitWidth: bar.isComic ? 30 : 28
            implicitHeight: bar.isComic ? 30 : 28
            radius: bar.isComic ? Theme.radiusSmall : Theme.radiusFull
            icon: "apps"
            iconSize: 18
            restColor: bar.isComic ? Theme.secondary : "transparent"
            showBorder: bar.isComic
            iconColor: bar.isComic ? Theme.frame : (highlighted ? Theme.accentText : Theme.barText)
            filled: highlighted
            highlighted: Shell.active === "launcher" && Shell.screen === bar.screen
            onClicked: Shell.toggle("launcher", bar.screen)
        }

        Clickable {
            id: hubChip
            implicitWidth: bar.isComic ? hubChipRow.implicitWidth + 18 : 28
            implicitHeight: bar.isComic ? 30 : 28
            radius: bar.isComic ? Theme.radiusSmall : Theme.radiusFull
            restColor: bar.isComic ? Theme.accent : "transparent"
            showBorder: bar.isComic
            highlighted: !bar.isComic && Shell.active === "bento" && Shell.screen === bar.screen
            onClicked: Shell.toggle("bento", bar.screen)

            RowLayout {
                id: hubChipRow
                anchors.centerIn: parent
                spacing: 5

                Icon {
                    name: "dashboard"
                    size: 17
                    color: bar.isComic ? Theme.accentText : (hubChip.highlighted ? Theme.accentText : Theme.barText)
                }

                Txt {
                    visible: bar.isComic
                    text: "Hub"
                    font.pixelSize: Theme.fontSmall + 1
                    font.weight: Font.Bold
                    color: Theme.accentText
                }
            }
        }

        Workspaces { screen: bar.screen }

        RowLayout {
            visible: bar.activeToplevel !== null
            Layout.leftMargin: 4
            Layout.rightMargin: 8
            Layout.maximumWidth: bar.width / 5
            spacing: 7

            IconImage {
                Layout.preferredWidth: 17
                Layout.preferredHeight: 17
                source: bar.activeToplevel ? Quickshell.iconPath(bar.activeEntry?.icon || bar.activeAppId, "application-x-executable") : ""
                asynchronous: true
            }

            Txt {
                Layout.fillWidth: true
                text: bar.activeToplevel?.title ?? ""
                color: Theme.barMuted
            }
        }
    }

    Island {
        visible: !bar.isCapsule
        anchors.centerIn: strip

        Clickable {
            id: clock
            implicitWidth: clockRow.implicitWidth + (bar.isComic ? 20 : 24)
            implicitHeight: bar.isComic ? 30 : 28
            radius: bar.isComic ? Theme.radiusSmall : Theme.radiusFull
            restColor: bar.isComic ? Theme.bannerSecondary : "transparent"
            showBorder: bar.isComic
            highlightColor: Theme.accent
            highlighted: Shell.active === "calendar" && Shell.screen === bar.screen
            onClicked: Shell.toggle("calendar", bar.screen)

            RowLayout {
                id: clockRow
                anchors.centerIn: parent
                spacing: 8

                Icon {
                    visible: Settings.doNotDisturb
                    name: "notifications_off"
                    size: 16
                    color: clock.highlighted ? Theme.accentText : Theme.barMuted
                }

                Txt {
                    text: Shell.now.toLocaleDateString(Qt.locale(), "ddd d. MMM")
                    color: clock.highlighted ? Theme.accentText : (bar.isComic ? Theme.frame : Theme.barMuted)
                }

                Txt {
                    text: Qt.formatDateTime(Shell.now, "HH:mm")
                    font.weight: Font.Bold
                    color: clock.highlighted ? Theme.accentText : (bar.isComic ? Theme.frame : Theme.barText)
                }

                Rectangle {
                    visible: Notifications.count > 0 && !Settings.doNotDisturb
                    Layout.preferredWidth: 7
                    Layout.preferredHeight: 7
                    radius: Theme.radiusFull
                    color: Theme.accent
                }
            }
        }
    }

    Island {
        visible: !bar.isCapsule
        anchors { right: strip.right; verticalCenter: strip.verticalCenter }

        Txt {
            visible: bar.isTactical
            Layout.rightMargin: 8
            text: `CPU ${SystemMetrics.cpuPercent}% · RAM ${SystemMetrics.memoryPercent}%`
            font.pixelSize: Theme.fontSmall
            color: Theme.barMuted
        }

        Clickable {
            id: nowPlaying
            acceptedButtons: Qt.LeftButton | Qt.MiddleButton
            visible: Media.active
            Layout.minimumWidth: 0
            Layout.preferredWidth: Math.min(nowPlayingRow.implicitWidth + 20, bar.width / 6)
            implicitHeight: 28
            onClicked: mouse => mouse.button === Qt.MiddleButton ? Media.player?.togglePlaying() : Shell.toggle("media", bar.screen)

            Behavior on Layout.preferredWidth { NumberAnimation { duration: Theme.duration; easing.type: Easing.OutCubic } }

            RowLayout {
                id: nowPlayingRow
                anchors { fill: parent; leftMargin: 10; rightMargin: 10 }
                spacing: 7

                Icon { name: Media.player?.isPlaying ? "graphic_eq" : "pause"; size: 17; color: Theme.accentInk }
                Txt {
                    Layout.fillWidth: true
                    Layout.maximumWidth: 210
                    text: [Media.player?.trackTitle, Media.player?.trackArtist].filter(Boolean).join("  ·  ")
                    font.pixelSize: Theme.fontSmall + 1
                    color: Theme.barText
                }
            }
        }

        TrayRow {}

        StatusTrigger { id: status }

        IconButton {
            implicitWidth: bar.isComic ? 30 : 28
            implicitHeight: bar.isComic ? 30 : 28
            radius: bar.isComic ? Theme.radiusSmall : Theme.radiusFull
            restColor: bar.isComic ? "#f5b8cb" : "transparent"
            showBorder: bar.isComic
            icon: "power_settings_new"
            iconSize: 18
            iconColor: bar.isComic ? Theme.frame : Theme.barText
            onClicked: Shell.toggle("session", bar.screen)
        }
    }

    LazyLoader {
        active: Shell.active === "settings" && Shell.screen === bar.screen
        QuickSettings { anchorItem: bar.isCapsule ? capsuleStatus : status; barWindow: bar }
    }

    LazyLoader {
        active: Shell.active === "calendar" && Shell.screen === bar.screen
        CalendarPanel { anchorItem: bar.isCapsule ? capsuleClock : clock; barWindow: bar }
    }

    LazyLoader {
        active: Shell.active === "media" && Shell.screen === bar.screen
        MediaPanel {
            anchorItem: bar.isCapsule ? (capsuleMedia.visible ? capsuleMedia : capsuleClock) : (nowPlaying.visible ? nowPlaying : clock)
            barWindow: bar
        }
    }

    IdleInhibitor {
        window: bar
        enabled: Shell.keepAwake
    }

    Rectangle {
        anchors { left: parent.left; right: parent.right }
        visible: !Theme.rice.barFloating
        y: Theme.rice.barBottom ? 0 : parent.height - 1
        height: 1
        color: Theme.barFrame
    }

    component Divider: Rectangle {
        implicitWidth: 1
        implicitHeight: 16
        color: Qt.alpha(Theme.barMuted, 0.25)
        Layout.leftMargin: 3
        Layout.rightMargin: 3
    }

    component TrayRow: Row {
        spacing: 2

        Repeater {
            model: SystemTray.items

            Clickable {
                id: trayEntry
                required property SystemTrayItem modelData
                acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
                width: 28
                height: 28
                onClicked: mouse => {
                    if (mouse.button === Qt.LeftButton && !modelData.onlyMenu) {
                        modelData.activate();
                    } else if (modelData.hasMenu) {
                        const position = bar.contentItem.mapFromItem(trayEntry, 0, Theme.rice.barBottom ? -6 : trayEntry.height + 6);
                        modelData.display(bar, position.x, position.y);
                    }
                }
                onWheel: wheel => modelData.scroll(wheel.angleDelta.y, false)

                IconImage {
                    anchors.centerIn: parent
                    implicitSize: 17
                    source: trayEntry.modelData.icon
                    asynchronous: true
                }
            }
        }
    }

    component StatusTrigger: Clickable {
        id: trigger
        implicitWidth: statusRow.implicitWidth + 18
        implicitHeight: bar.isComic ? 30 : 28
        radius: bar.isComic ? Theme.radiusSmall : Theme.radiusFull
        restColor: bar.isComic ? Theme.surface : "transparent"
        showBorder: bar.isComic
        highlightColor: Theme.accent
        highlighted: Shell.active === "settings" && Shell.screen === bar.screen
        onClicked: Shell.toggle("settings", bar.screen)
        onWheel: wheel => Audio.step(wheel.angleDelta.y > 0 ? 0.05 : -0.05)

        RowLayout {
            id: statusRow
            anchors.centerIn: parent
            spacing: 8

            Icon { visible: Shell.keepAwake; name: "coffee"; size: 16; color: Theme.warning }
            Icon { name: Connectivity.icon; size: 17; color: trigger.highlighted ? Theme.accentText : Theme.barText }
            Icon {
                visible: Bluetooth.defaultAdapter?.enabled ?? false
                name: Bluetooth.devices.values.some(device => device.connected) ? "bluetooth_connected" : "bluetooth"
                size: 17
                color: trigger.highlighted ? Theme.accentText : Theme.barText
            }
            Icon { name: Audio.icon; size: 17; color: trigger.highlighted ? Theme.accentText : Theme.barText }

            RowLayout {
                visible: bar.battery?.isLaptopBattery ?? false
                spacing: 3

                Icon {
                    name: bar.batteryCharging ? "battery_charging_full"
                        : bar.batteryLevel < 0.1 ? "battery_alert"
                        : bar.batteryLevel > 0.95 ? "battery_full"
                        : `battery_${Math.round(bar.batteryLevel * 6)}_bar`
                    size: 17
                    color: bar.batteryLevel < 0.15 && !bar.batteryCharging ? Theme.error
                        : trigger.highlighted ? Theme.accentText : Theme.barText
                }

                Txt {
                    text: `${Math.round(bar.batteryLevel * 100)}%`
                    font.pixelSize: Theme.fontSmall + 1
                    color: trigger.highlighted ? Theme.accentText : Theme.barText
                }
            }
        }
    }

    component Island: Box {
        default property alias content: row.data

        implicitWidth: row.implicitWidth + (Theme.rice.barFloating ? 16 : 0)
        implicitHeight: Theme.barHeight
        radius: Theme.radiusFull
        color: Theme.rice.barFloating ? Theme.barSurface : "transparent"
        border.width: Theme.rice.barFloating ? Theme.borderWidth : 0
        border.color: Theme.barFrame

        Rectangle {
            visible: Theme.rice.barFloating && Theme.hardShadow > 0
            x: 3
            y: 3
            width: parent.width
            height: parent.height
            radius: parent.radius
            color: Theme.shadowColor
            z: -1
        }

        RowLayout {
            id: row
            anchors.centerIn: parent
            spacing: 5
        }
    }
}
