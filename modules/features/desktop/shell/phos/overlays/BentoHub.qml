pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.UPower
import Quickshell.Widgets
import qs.theme
import qs.services
import qs.components

Overlay {
    id: root

    name: "bento"

    Component.onCompleted: SystemMetrics.active = true
    Component.onDestruction: SystemMetrics.active = false

    readonly property UPowerDevice battery: UPower.displayDevice
    readonly property int batteryPercent: Math.round((battery?.percentage ?? 0) * 100)

    Card {
        id: sheet
        anchors.centerIn: parent
        width: Math.min(780, parent.width - 80)
        height: column.implicitHeight + 44

        property real reveal: 0
        opacity: reveal
        scale: 0.94 + 0.06 * reveal

        Component.onCompleted: revealAnim.start()

        NumberAnimation {
            id: revealAnim
            target: sheet
            property: "reveal"
            from: 0
            to: 1
            duration: Theme.rice.motion === "snap" ? 130 : 220
            easing.type: Theme.rice.motion === "spring" ? Easing.OutBack : Easing.OutCubic
            easing.overshoot: 0.75
        }

        MouseArea { anchors.fill: parent }

        ColumnLayout {
            id: column
            anchors.fill: parent
            anchors.margins: 22
            spacing: 14

            RowLayout {
                Layout.fillWidth: true
                spacing: 10

                Rectangle {
                    implicitWidth: headerRow.implicitWidth + (Theme.rice.key === "sekaipop" ? 20 : 0)
                    implicitHeight: Theme.rice.key === "sekaipop" ? 32 : headerRow.implicitHeight
                    radius: Theme.radiusFull
                    color: Theme.rice.key === "sekaipop" ? Theme.bannerTint : "transparent"
                    border.width: Theme.rice.key === "sekaipop" ? 2 : 0
                    border.color: Theme.frame

                    RowLayout {
                        id: headerRow
                        anchors.centerIn: parent
                        spacing: 8

                        Icon { name: "dashboard"; size: 18; color: Theme.rice.key === "sekaipop" ? Theme.text : Theme.accentInk }
                        Txt {
                            text: `${Theme.rice.name} Hub`
                            font.pixelSize: Theme.rice.key === "sekaipop" ? Theme.fontBody + 1 : Theme.fontTitle
                            font.weight: Font.Bold
                        }
                    }
                }

                Item { Layout.fillWidth: true }

                Txt {
                    text: Shell.now.toLocaleDateString(Qt.locale(), "dddd, d. MMMM")
                    color: Theme.textMuted
                    font.pixelSize: Theme.fontSmall + 1
                }

                IconButton { icon: "palette"; onClicked: Shell.toggle("style", root.screen) }
                IconButton { icon: "close"; onClicked: Shell.active = "" }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 12

                BentoTile {
                    Layout.fillWidth: true
                    Layout.preferredWidth: 1.15
                    implicitHeight: 148

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 14
                        spacing: 6

                        Txt {
                            text: Qt.formatDateTime(Shell.now, "HH:mm")
                            font.family: Theme.displayFamily
                            font.pixelSize: 44
                            font.weight: Theme.rice.displayWeight
                            lineHeight: 0.95
                        }

                        RowLayout {
                            spacing: 8
                            visible: Weather.ready

                            Icon { name: Weather.icon; size: 19; color: Theme.accentInk }
                            Txt {
                                text: `${Math.round(Weather.temperature)}° ${Weather.condition}`
                                font.pixelSize: Theme.fontSmall + 1
                                color: Theme.textMuted
                            }
                        }

                        Item { Layout.fillHeight: true }

                        Txt {
                            visible: root.battery?.isLaptopBattery ?? false
                            text: `Battery ${root.batteryPercent}%${SystemMetrics.powerWatts > 0 ? `  ·  ${SystemMetrics.powerWatts.toFixed(1)} W` : ""}`
                            font.pixelSize: Theme.fontSmall
                            color: Theme.textFaint
                        }
                    }
                }

                BentoTile {
                    Layout.fillWidth: true
                    Layout.preferredWidth: 1.1
                    implicitHeight: 148

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 14
                        spacing: 10

                        Txt {
                            text: "System Telemetry"
                            font.pixelSize: Theme.fontSmall + 1
                            font.weight: Font.DemiBold
                            color: Theme.textMuted
                        }

                        MetricBar { label: "CPU"; value: SystemMetrics.cpuPercent; suffix: "%"; fill: Theme.accent }
                        MetricBar { label: "RAM"; value: SystemMetrics.memoryPercent; suffix: "%"; fill: Theme.secondary }
                        MetricBar {
                            label: "TEMP"
                            value: Math.min(100, SystemMetrics.temperatureCelsius)
                            suffix: "°C"
                            fill: SystemMetrics.temperatureCelsius > 80 ? Theme.warning : Theme.accent
                        }
                    }
                }

                BentoTile {
                    Layout.fillWidth: true
                    Layout.preferredWidth: 1.1
                    implicitHeight: 148

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 14
                        spacing: 8

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 10

                            ClippingRectangle {
                                Layout.preferredWidth: 46
                                Layout.preferredHeight: 46
                                radius: Theme.radiusSmall
                                color: Theme.surfaceHigh
                                border.width: Theme.borderWidth > 1 ? 1.5 : 0
                                border.color: Theme.frame

                                Image {
                                    id: mediaArt
                                    anchors.fill: parent
                                    source: Media.player?.trackArtUrl ?? ""
                                    fillMode: Image.PreserveAspectCrop
                                    asynchronous: true
                                }

                                Icon {
                                    anchors.centerIn: parent
                                    visible: mediaArt.status !== Image.Ready
                                    name: "music_note"
                                    size: 22
                                    color: Theme.textFaint
                                }
                            }

                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 1

                                Txt {
                                    Layout.fillWidth: true
                                    text: Media.active ? (Media.player?.trackTitle || "Playing") : "Nothing playing"
                                    font.weight: Font.DemiBold
                                }

                                Txt {
                                    Layout.fillWidth: true
                                    text: Media.active ? (Media.player?.trackArtist || Media.player?.identity || "") : "Open a player"
                                    font.pixelSize: Theme.fontSmall
                                    color: Theme.textMuted
                                }
                            }
                        }

                        Item { Layout.fillHeight: true }

                        RowLayout {
                            Layout.alignment: Qt.AlignHCenter
                            spacing: 8

                            IconButton {
                                icon: "skip_previous"
                                filled: true
                                enabled: Media.player?.canGoPrevious ?? false
                                onClicked: Media.player?.previous()
                            }

                            IconButton {
                                icon: Media.player?.isPlaying ? "pause" : "play_arrow"
                                filled: true
                                highlighted: Media.active
                                enabled: Media.active
                                onClicked: Media.player?.togglePlaying()
                            }

                            IconButton {
                                icon: "skip_next"
                                filled: true
                                enabled: Media.player?.canGoNext ?? false
                                onClicked: Media.player?.next()
                            }
                        }
                    }
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                QuickToggle {
                    icon: Connectivity.icon
                    label: Connectivity.wired ? "Ethernet" : "Wi-Fi"
                    active: Connectivity.enabled
                    onClicked: Connectivity.toggle()
                }

                QuickToggle {
                    icon: "nightlight"
                    label: `Night · ${Shell.nightLightLabel}`
                    active: Shell.nightLight
                    onClicked: Shell.cycleNightLight()
                }

                QuickToggle {
                    icon: Settings.doNotDisturb ? "notifications_off" : "notifications"
                    label: "Do not disturb"
                    active: Settings.doNotDisturb
                    onClicked: Settings.doNotDisturb = !Settings.doNotDisturb
                }

                QuickToggle {
                    icon: "coffee"
                    label: "Keep awake"
                    active: Shell.keepAwake
                    onClicked: Shell.keepAwake = !Shell.keepAwake
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                LaunchChip { icon: "terminal"; label: "Terminal"; command: ["uwsm", "app", "--", "kitty"] }
                LaunchChip { icon: "public"; label: "Browser"; command: ["uwsm", "app", "--", "google-chrome-stable"] }
                LaunchChip { icon: "code"; label: "VS Code"; command: ["uwsm", "app", "--", "code.desktop"] }
                LaunchChip { icon: "smart_toy"; label: "T3 Code"; command: ["uwsm", "app", "--", "t3code.desktop"] }
                LaunchChip { icon: "folder"; label: "Files"; command: ["uwsm", "app", "--", "org.gnome.Nautilus.desktop"] }
            }
        }
    }

    component BentoTile: Box {
        radius: Theme.radius
        color: Theme.surface
        border.width: Theme.borderWidth
        border.color: Theme.outline
    }

    component MetricBar: ColumnLayout {
        id: metric
        property string label
        property int value
        property string suffix
        property color fill

        Layout.fillWidth: true
        spacing: 3

        RowLayout {
            Layout.fillWidth: true
            Txt { text: metric.label; font.pixelSize: Theme.fontSmall; font.weight: Font.DemiBold; color: Theme.textMuted }
            Item { Layout.fillWidth: true }
            Txt { text: `${metric.value}${metric.suffix}`; font.pixelSize: Theme.fontSmall; font.weight: Font.Bold }
        }

        Box {
            Layout.fillWidth: true
            implicitHeight: 7
            radius: Theme.radiusFull
            color: Theme.surfaceHigh
            border.width: Theme.borderWidth > 1 ? 1 : 0
            border.color: Theme.frame

            Box {
                width: Math.max(height, parent.width * Math.min(1, metric.value / 100))
                height: parent.height
                radius: Theme.radiusFull
                color: metric.fill
                Behavior on width { NumberAnimation { duration: Theme.duration; easing.type: Easing.OutCubic } }
            }
        }
    }

    component QuickToggle: Clickable {
        id: toggle
        property string icon
        property string label
        property bool active: false

        Layout.fillWidth: true
        implicitHeight: 42
        radius: Theme.morphPill && active ? 999 : Theme.radius
        highlighted: active
        restColor: Theme.surfaceHigh
        tactileShadow: Theme.hardShadow > 0
        showBorder: Theme.borderWidth > 1

        RowLayout {
            anchors.centerIn: parent
            spacing: 7

            Icon {
                name: toggle.icon
                size: 18
                filled: toggle.active
                color: toggle.active ? Theme.accentText : Theme.text
            }

            Txt {
                text: toggle.label
                font.pixelSize: Theme.fontSmall + 1
                font.weight: Font.Medium
                color: toggle.active ? Theme.accentText : Theme.text
            }
        }
    }

    component LaunchChip: Clickable {
        id: chip
        property string icon
        property string label
        property var command

        Layout.fillWidth: true
        implicitHeight: 38
        radius: Theme.radiusSmall
        restColor: Theme.surface
        tactileShadow: Theme.hardShadow > 0
        showBorder: Theme.borderWidth > 1
        onClicked: {
            Quickshell.execDetached(chip.command);
            Shell.active = "";
        }

        RowLayout {
            anchors.centerIn: parent
            spacing: 6

            Icon { name: chip.icon; size: 17; color: Theme.accentInk }
            Txt { text: chip.label; font.pixelSize: Theme.fontSmall + 1; font.weight: Font.Medium }
        }
    }
}
