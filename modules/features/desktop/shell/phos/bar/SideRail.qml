pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Bluetooth
import Quickshell.Services.SystemTray
import Quickshell.Services.UPower
import Quickshell.Wayland
import Quickshell.Widgets
import qs.theme
import qs.services
import qs.components
import qs.panels

Scope {
    id: scope

    required property ShellScreen screen

    readonly property UPowerDevice battery: UPower.displayDevice
    readonly property real batteryLevel: battery?.percentage ?? 0
    readonly property bool batteryCharging: battery?.state === UPowerDeviceState.Charging || battery?.state === UPowerDeviceState.FullyCharged

    PanelWindow {
        id: leftRail

        screen: scope.screen
        anchors { left: true; top: true; bottom: true }
        implicitWidth: Theme.barWidth + Theme.barInset + 6
        exclusiveZone: Theme.barWidth + Theme.barInset + 2
        color: "transparent"
        WlrLayershell.namespace: "phos-bar"
        WlrLayershell.layer: WlrLayer.Top

        Item {
            anchors {
                fill: parent
                leftMargin: Theme.barInset
                topMargin: 12
                bottomMargin: 12
                rightMargin: 6
            }

            Rectangle {
                x: 0
                y: 4
                width: parent.width
                height: parent.height
                radius: 999
                color: Theme.shadowColor
            }

            Box {
                anchors.fill: parent
                radius: 999
                color: Theme.barSurface
                border.width: Theme.borderWidth
                border.color: Theme.barFrame

                ColumnLayout {
                    anchors { fill: parent; topMargin: 10; bottomMargin: 10; leftMargin: 5; rightMargin: 5 }
                    spacing: 8

                    IconButton {
                        Layout.alignment: Qt.AlignHCenter
                        implicitWidth: 36
                        implicitHeight: 36
                        icon: "apps"
                        iconSize: 20
                        iconColor: highlighted ? Theme.accentText : Theme.barText
                        filled: highlighted
                        highlighted: Shell.active === "launcher" && Shell.screen === leftRail.screen
                        onClicked: Shell.toggle("launcher", leftRail.screen)
                    }

                    IconButton {
                        Layout.alignment: Qt.AlignHCenter
                        implicitWidth: 34
                        implicitHeight: 34
                        icon: "dashboard"
                        iconSize: 18
                        iconColor: highlighted ? Theme.accentText : Theme.barText
                        filled: highlighted
                        highlighted: Shell.active === "bento" && Shell.screen === leftRail.screen
                        onClicked: Shell.toggle("bento", leftRail.screen)
                    }

                    Column {
                        Layout.alignment: Qt.AlignHCenter
                        spacing: 4
                        visible: SystemTray.items.values.length > 0

                        Repeater {
                            model: SystemTray.items

                            Clickable {
                                id: trayEntry
                                required property SystemTrayItem modelData
                                acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
                                width: 32
                                height: 32
                                onClicked: mouse => {
                                    if (mouse.button === Qt.LeftButton && !modelData.onlyMenu) {
                                        modelData.activate();
                                    } else if (modelData.hasMenu) {
                                        const pos = leftRail.contentItem.mapFromItem(trayEntry, trayEntry.width + 8, 0);
                                        modelData.display(leftRail, pos.x, pos.y);
                                    }
                                }

                                IconImage {
                                    anchors.centerIn: parent
                                    implicitSize: 17
                                    source: trayEntry.modelData.icon
                                    asynchronous: true
                                }
                            }
                        }
                    }

                    Item { Layout.fillHeight: true }

                    Workspaces {
                        Layout.alignment: Qt.AlignHCenter
                        screen: leftRail.screen
                        vertical: true
                    }

                    Rectangle {
                        Layout.alignment: Qt.AlignHCenter
                        implicitWidth: 22
                        implicitHeight: 2
                        radius: 1
                        color: Qt.alpha(Theme.barMuted, 0.35)
                    }

                    Clickable {
                        id: railClock
                        Layout.alignment: Qt.AlignHCenter
                        implicitWidth: 42
                        implicitHeight: clockStack.implicitHeight + 14
                        radius: 14
                        highlightColor: Theme.accent
                        highlighted: Shell.active === "calendar" && Shell.screen === leftRail.screen
                        onClicked: Shell.toggle("calendar", leftRail.screen)

                        ColumnLayout {
                            id: clockStack
                            anchors.centerIn: parent
                            spacing: 1

                            Txt {
                                Layout.alignment: Qt.AlignHCenter
                                text: Qt.formatDateTime(Shell.now, "HH")
                                font.pixelSize: 14
                                font.weight: Font.ExtraBold
                                color: railClock.highlighted ? Theme.accentText : Theme.barText
                            }

                            Txt {
                                Layout.alignment: Qt.AlignHCenter
                                text: Qt.formatDateTime(Shell.now, "mm")
                                font.pixelSize: 14
                                font.weight: Font.ExtraBold
                                color: railClock.highlighted ? Theme.accentText : Theme.accent
                            }

                            Txt {
                                Layout.alignment: Qt.AlignHCenter
                                Layout.topMargin: 2
                                text: Qt.formatDateTime(Shell.now, "dd.MM")
                                font.pixelSize: 10
                                font.weight: Font.Bold
                                color: railClock.highlighted ? Theme.accentText : Theme.barMuted
                            }
                        }
                    }

                    IconButton {
                        id: railMedia
                        visible: Media.active
                        Layout.alignment: Qt.AlignHCenter
                        implicitWidth: 34
                        implicitHeight: 34
                        icon: Media.player?.isPlaying ? "graphic_eq" : "music_note"
                        iconSize: 18
                        iconColor: highlighted ? Theme.accentText : Theme.accent
                        highlighted: Shell.active === "media" && Shell.screen === leftRail.screen
                        onClicked: Shell.toggle("media", leftRail.screen)
                    }

                    Item { Layout.fillHeight: true }

                    Clickable {
                        id: railStatus
                        Layout.alignment: Qt.AlignHCenter
                        implicitWidth: 40
                        implicitHeight: statusCol.implicitHeight + 16
                        radius: 14
                        highlightColor: Theme.accent
                        highlighted: Shell.active === "settings" && Shell.screen === leftRail.screen
                        onClicked: Shell.toggle("settings", leftRail.screen)
                        onWheel: wheel => Audio.step(wheel.angleDelta.y > 0 ? 0.05 : -0.05)

                        ColumnLayout {
                            id: statusCol
                            anchors.centerIn: parent
                            spacing: 7

                            Icon {
                                Layout.alignment: Qt.AlignHCenter
                                name: Connectivity.icon
                                size: 17
                                color: railStatus.highlighted ? Theme.accentText : Theme.barText
                            }

                            Icon {
                                Layout.alignment: Qt.AlignHCenter
                                visible: Bluetooth.defaultAdapter?.enabled ?? false
                                name: Bluetooth.devices.values.some(d => d.connected) ? "bluetooth_connected" : "bluetooth"
                                size: 17
                                color: railStatus.highlighted ? Theme.accentText : Theme.barText
                            }

                            Icon {
                                Layout.alignment: Qt.AlignHCenter
                                name: Audio.icon
                                size: 17
                                color: railStatus.highlighted ? Theme.accentText : Theme.barText
                            }

                            Txt {
                                Layout.alignment: Qt.AlignHCenter
                                visible: scope.battery?.isLaptopBattery ?? false
                                text: `${Math.round(scope.batteryLevel * 100)}%`
                                font.pixelSize: 10
                                font.weight: Font.ExtraBold
                                color: scope.batteryLevel < 0.15 && !scope.batteryCharging ? Theme.error
                                    : railStatus.highlighted ? Theme.accentText : Theme.barText
                            }
                        }
                    }

                    IconButton {
                        Layout.alignment: Qt.AlignHCenter
                        implicitWidth: 36
                        implicitHeight: 36
                        icon: "power_settings_new"
                        iconSize: 19
                        iconColor: Theme.barText
                        onClicked: Shell.toggle("session", leftRail.screen)
                    }
                }
            }
        }

        LazyLoader {
            active: Shell.active === "settings" && Shell.screen === leftRail.screen
            QuickSettings { anchorItem: railStatus; barWindow: leftRail }
        }

        LazyLoader {
            active: Shell.active === "calendar" && Shell.screen === leftRail.screen
            CalendarPanel { anchorItem: railClock; barWindow: leftRail }
        }

        LazyLoader {
            active: Shell.active === "media" && Shell.screen === leftRail.screen
            MediaPanel { anchorItem: railMedia.visible ? railMedia : railClock; barWindow: leftRail }
        }

        IdleInhibitor {
            window: leftRail
            enabled: Shell.keepAwake
        }
    }

    PanelWindow {
        id: rightDock

        screen: scope.screen
        anchors { right: true }
        margins.right: 10
        implicitWidth: 50
        implicitHeight: dockCol.implicitHeight + 28
        exclusionMode: ExclusionMode.Ignore
        exclusiveZone: 0
        color: "transparent"
        WlrLayershell.namespace: "phos-bar"
        WlrLayershell.layer: WlrLayer.Top

        Item {
            anchors { fill: parent; topMargin: 2; bottomMargin: 6; rightMargin: 2 }

            Rectangle {
                x: 0
                y: 4
                width: parent.width
                height: parent.height
                radius: 999
                color: Theme.shadowColor
            }

            Box {
                anchors.fill: parent
                radius: 999
                color: Theme.barSurface
                border.width: Theme.borderWidth
                border.color: Theme.barFrame

                ColumnLayout {
                    id: dockCol
                    anchors.centerIn: parent
                    spacing: 6

                    IconButton {
                        icon: "search"
                        iconColor: Theme.barText
                        onClicked: Shell.toggle("launcher", rightDock.screen)
                    }

                    IconButton {
                        icon: "folder"
                        iconColor: Theme.barText
                        onClicked: Quickshell.execDetached(["uwsm", "app", "--", "org.gnome.Nautilus.desktop"])
                    }

                    IconButton {
                        icon: "content_paste"
                        iconColor: highlighted ? Theme.accentText : Theme.barText
                        highlighted: Shell.active === "clipboard" && Shell.screen === rightDock.screen
                        onClicked: Shell.toggle("clipboard", rightDock.screen)
                    }

                    IconButton {
                        icon: "palette"
                        iconColor: highlighted ? Theme.accentText : Theme.barText
                        highlighted: Shell.active === "style" && Shell.screen === rightDock.screen
                        onClicked: Shell.toggle("style", rightDock.screen)
                    }

                    Rectangle {
                        Layout.alignment: Qt.AlignHCenter
                        implicitWidth: 20
                        implicitHeight: 2
                        radius: 1
                        color: Qt.alpha(Theme.barMuted, 0.35)
                    }

                    IconButton {
                        icon: "terminal"
                        iconColor: Theme.secondary
                        onClicked: Quickshell.execDetached(["uwsm", "app", "--", "kitty"])
                    }

                    IconButton {
                        icon: "public"
                        iconColor: Theme.accent
                        onClicked: Quickshell.execDetached(["uwsm", "app", "--", "google-chrome-stable"])
                    }

                    Rectangle {
                        Layout.alignment: Qt.AlignHCenter
                        implicitWidth: 20
                        implicitHeight: 2
                        radius: 1
                        color: Qt.alpha(Theme.barMuted, 0.35)
                    }

                    IconButton {
                        icon: Settings.showWidgets ? "widgets" : "visibility_off"
                        iconColor: Settings.showWidgets ? Theme.accentText : Theme.barMuted
                        highlighted: Settings.showWidgets
                        onClicked: Settings.showWidgets = !Settings.showWidgets
                    }
                }
            }
        }
    }
}
