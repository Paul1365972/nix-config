pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import Quickshell.Services.UPower
import Quickshell.Wayland
import Quickshell.Widgets
import qs.theme
import qs.services
import qs.components

PanelWindow {
    id: root

    readonly property bool uncovered: (Hyprland.monitorFor(screen)?.activeWorkspace?.toplevels.values.length ?? 0) === 0

    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    color: Theme.background
    WlrLayershell.layer: WlrLayer.Background
    WlrLayershell.namespace: "phos-wallpaper"

    Image {
        id: picture
        anchors.fill: parent
        source: Wallpapers.source
        sourceSize.width: root.screen.width * root.screen.devicePixelRatio
        sourceSize.height: root.screen.height * root.screen.devicePixelRatio
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        opacity: status === Image.Ready ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: Theme.durationSlow } }
    }

    Backdrop {
        anchors.fill: parent
        pictured: picture.opacity === 1
        animated: root.uncovered && !UPower.onBattery && !Shell.powerSaving
    }

    ColumnLayout {
        anchors { left: parent.left; bottom: parent.bottom; leftMargin: 72; bottomMargin: 80 }
        visible: Theme.rice.desktopClock
        spacing: 4

        Txt {
            text: Qt.formatDateTime(Shell.now, "HH:mm")
            font.family: Theme.displayFamily
            font.pixelSize: Theme.fontDisplay
            font.weight: Theme.rice.displayWeight
            color: "#ffffff"
            style: Text.Raised
            styleColor: Qt.alpha("#000000", 0.45)
        }

        Txt {
            text: Shell.now.toLocaleDateString(Qt.locale(), "dddd, d. MMMM")
            font.pixelSize: Theme.fontTitle + 6
            color: Qt.alpha("#ffffff", 0.9)
            style: Text.Raised
            styleColor: Qt.alpha("#000000", 0.45)
        }

        RowLayout {
            Layout.topMargin: 14
            spacing: 12

            Pill {
                visible: Weather.ready
                Icon { name: Weather.icon; size: 22; color: Theme.accent }
                Txt { text: `${Math.round(Weather.temperature)}°  ${Weather.condition}` }
            }

            Pill {
                visible: Media.active

                ClippingRectangle {
                    Layout.preferredWidth: 26
                    Layout.preferredHeight: 26
                    radius: Theme.radiusSmall
                    color: Theme.surfaceHigh

                    Image {
                        anchors.fill: parent
                        source: Media.player?.trackArtUrl ?? ""
                        fillMode: Image.PreserveAspectCrop
                        asynchronous: true
                    }
                }

                Txt {
                    Layout.maximumWidth: 280
                    text: [Media.player?.trackTitle, Media.player?.trackArtist].filter(Boolean).join("  ·  ")
                }

                IconButton {
                    implicitWidth: 28
                    implicitHeight: 28
                    icon: Media.player?.isPlaying ? "pause" : "play_arrow"
                    filled: true
                    onClicked: Media.player?.togglePlaying()
                }
            }
        }
    }

    component Pill: Box {
        default property alias content: row.data

        implicitWidth: row.implicitWidth + 28
        implicitHeight: 44
        radius: Theme.radiusFull
        color: Theme.panel
        border.width: 1
        border.color: Theme.frame

        RowLayout {
            id: row
            anchors.centerIn: parent
            spacing: 10
        }
    }
}
