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

    readonly property HyprlandToplevel activeToplevel: {
        const active = Hyprland.activeToplevel;
        return active && active.workspace?.id === Hyprland.monitorFor(bar.screen)?.activeWorkspace?.id ? active : null;
    }
    readonly property string activeAppId: activeToplevel?.wayland?.appId ?? ""
    readonly property DesktopEntry activeEntry: activeAppId ? DesktopEntries.heuristicLookup(activeAppId) : null
    readonly property UPowerDevice battery: UPower.displayDevice
    readonly property real batteryLevel: battery?.percentage ?? 0
    readonly property bool batteryCharging: battery?.state === UPowerDeviceState.Charging || battery?.state === UPowerDeviceState.FullyCharged
    readonly property int shadowPad: Theme.rice.barFloating && Theme.hardShadow > 0 ? 3 : 0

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

    Island {
        anchors { left: strip.left; verticalCenter: strip.verticalCenter }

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

        RowLayout {
            visible: bar.activeToplevel !== null
            Layout.leftMargin: 4
            Layout.rightMargin: 8
            Layout.maximumWidth: bar.width / 5
            spacing: 8

            IconImage {
                Layout.preferredWidth: 18
                Layout.preferredHeight: 18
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
        anchors.centerIn: strip

        Clickable {
            id: clock

            implicitWidth: clockRow.implicitWidth + 24
            implicitHeight: 28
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
                    color: clock.highlighted ? Theme.accentText : Theme.barMuted
                }

                Txt {
                    text: Qt.formatDateTime(Shell.now, "HH:mm")
                    font.weight: Font.DemiBold
                    color: clock.highlighted ? Theme.accentText : Theme.barText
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
        anchors { right: strip.right; verticalCenter: strip.verticalCenter }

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

                Icon {
                    name: Media.player?.isPlaying ? "graphic_eq" : "pause"
                    size: 17
                    color: Theme.accent
                }

                Txt {
                    Layout.fillWidth: true
                    Layout.maximumWidth: 210
                    text: [Media.player?.trackTitle, Media.player?.trackArtist].filter(Boolean).join("  ·  ")
                    font.pixelSize: Theme.fontSmall + 1
                    color: Theme.barText
                }

                RowLayout {
                    visible: nowPlaying.containsMouse
                    spacing: 2

                    IconButton {
                        implicitWidth: 22
                        implicitHeight: 22
                        icon: "skip_previous"
                        iconSize: 15
                        iconColor: Theme.barText
                        onClicked: Media.player?.previous()
                    }

                    IconButton {
                        implicitWidth: 22
                        implicitHeight: 22
                        icon: Media.player?.isPlaying ? "pause" : "play_arrow"
                        iconSize: 16
                        iconColor: Theme.accent
                        onClicked: Media.player?.togglePlaying()
                    }

                    IconButton {
                        implicitWidth: 22
                        implicitHeight: 22
                        icon: "skip_next"
                        iconSize: 15
                        iconColor: Theme.barText
                        onClicked: Media.player?.next()
                    }
                }
            }
        }

        Row {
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

        Clickable {
            id: status

            implicitWidth: statusRow.implicitWidth + 20
            implicitHeight: 28
            highlightColor: Theme.accent
            highlighted: Shell.active === "settings" && Shell.screen === bar.screen
            onClicked: Shell.toggle("settings", bar.screen)
            onWheel: wheel => Audio.step(wheel.angleDelta.y > 0 ? 0.05 : -0.05)

            RowLayout {
                id: statusRow
                anchors.centerIn: parent
                spacing: 9

                Icon { visible: Shell.keepAwake; name: "coffee"; size: 17; color: Theme.warning }
                Icon { name: Connectivity.icon; size: 17; color: status.highlighted ? Theme.accentText : Theme.barText }
                Icon {
                    visible: Bluetooth.defaultAdapter?.enabled ?? false
                    name: Bluetooth.devices.values.some(device => device.connected) ? "bluetooth_connected" : "bluetooth"
                    size: 17
                    color: status.highlighted ? Theme.accentText : Theme.barText
                }
                Icon { name: Audio.icon; size: 18; color: status.highlighted ? Theme.accentText : Theme.barText }

                RowLayout {
                    visible: bar.battery?.isLaptopBattery ?? false
                    spacing: 3

                    Icon {
                        name: bar.batteryCharging ? "battery_charging_full"
                            : bar.batteryLevel < 0.1 ? "battery_alert"
                            : bar.batteryLevel > 0.95 ? "battery_full"
                            : `battery_${Math.round(bar.batteryLevel * 6)}_bar`
                        size: 18
                        color: bar.batteryLevel < 0.15 && !bar.batteryCharging ? Theme.error
                            : status.highlighted ? Theme.accentText : Theme.barText
                    }

                    Txt {
                        text: `${Math.round(bar.batteryLevel * 100)}%`
                        font.pixelSize: Theme.fontSmall + 1
                        color: status.highlighted ? Theme.accentText : Theme.barText
                    }
                }
            }
        }

        IconButton {
            implicitWidth: 28
            implicitHeight: 28
            icon: "power_settings_new"
            iconSize: 19
            iconColor: Theme.barText
            onClicked: Shell.toggle("session", bar.screen)
        }
    }

    LazyLoader {
        active: Shell.active === "settings" && Shell.screen === bar.screen
        QuickSettings { anchorItem: status; barWindow: bar }
    }

    LazyLoader {
        active: Shell.active === "calendar" && Shell.screen === bar.screen
        CalendarPanel { anchorItem: clock; barWindow: bar }
    }

    LazyLoader {
        active: Shell.active === "media" && Shell.screen === bar.screen
        MediaPanel { anchorItem: nowPlaying.visible ? nowPlaying : clock; barWindow: bar }
    }

    IdleInhibitor {
        window: bar
        enabled: Shell.keepAwake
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

    Rectangle {
        anchors { left: parent.left; right: parent.right }
        visible: !Theme.rice.barFloating
        y: Theme.rice.barBottom ? 0 : parent.height - 1
        height: 1
        color: Theme.barFrame
    }

    component Island: Box {
        default property alias content: row.data

        implicitWidth: row.implicitWidth + (Theme.rice.barFloating ? 14 : 0)
        implicitHeight: Theme.barHeight
        radius: Theme.radiusFull
        color: Theme.rice.barFloating ? Theme.barSurface : "transparent"
        border.width: Theme.rice.barFloating ? Theme.borderWidth : 0
        border.color: Theme.barFrame

        Rectangle {
            visible: Theme.rice.barFloating && Theme.hardShadow > 0
            x: Theme.rice.key === "sekaipop" ? 0 : 3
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
            spacing: 4
        }
    }
}
