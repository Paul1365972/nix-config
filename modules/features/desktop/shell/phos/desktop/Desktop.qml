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
    readonly property bool allowMotion: uncovered && !UPower.onBattery && !Shell.powerSaving
    readonly property bool isHiganArt: !Wallpapers.usingImage || Wallpapers.path.endsWith("/higan.jpg")

    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    color: Theme.background
    WlrLayershell.layer: WlrLayer.Background
    WlrLayershell.namespace: "phos-wallpaper"
    WlrLayershell.keyboardFocus: Theme.rice.key === "sekaipop" && Settings.showWidgets ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None

    WallpaperLayer {
        id: wallpaper
        anchors.fill: parent
        screen: root.screen
        animated: root.allowMotion
    }

    Backdrop {
        anchors.fill: parent
        pictured: Wallpapers.usingImage
        allowOverlayEffects: root.isHiganArt
        animated: root.allowMotion
    }

    Loader {
        active: Theme.rice.key === "sekaipop"
        anchors { left: parent.left; verticalCenter: parent.verticalCenter; leftMargin: Theme.barWidth + Theme.barInset + 22 }
        opacity: Settings.showWidgets ? 1 : 0
        scale: Settings.showWidgets ? 1 : 0.96
        visible: opacity > 0.01
        Behavior on opacity { NumberAnimation { duration: Theme.duration } }
        Behavior on scale { NumberAnimation { duration: Theme.duration; easing.type: Easing.OutCubic } }
        source: "SekaiLeftWidgets.qml"
    }

    Loader {
        active: Theme.rice.key === "sekaipop"
        anchors { right: parent.right; verticalCenter: parent.verticalCenter; rightMargin: 74 }
        opacity: Settings.showWidgets ? 1 : 0
        scale: Settings.showWidgets ? 1 : 0.96
        visible: opacity > 0.01
        Behavior on opacity { NumberAnimation { duration: Theme.duration } }
        Behavior on scale { NumberAnimation { duration: Theme.duration; easing.type: Easing.OutCubic } }
        source: "SekaiRightWidgets.qml"
    }

    Card {
        anchors { left: parent.left; bottom: parent.bottom; leftMargin: 56; bottomMargin: Theme.rice.barBottom ? 76 : 56 }
        visible: Theme.rice.desktopClock && Theme.rice.clockStyle !== "flip"
        width: clockColumn.implicitWidth + 44
        height: clockColumn.implicitHeight + 36

        ColumnLayout {
            id: clockColumn
            anchors { left: parent.left; top: parent.top; leftMargin: 22; topMargin: 18 }
            spacing: 4

            Txt {
                text: Qt.formatDateTime(Shell.now, "HH:mm")
                font.family: Theme.displayFamily
                font.pixelSize: Theme.fontDisplay * 0.88
                font.weight: Theme.rice.displayWeight
                color: Theme.text
            }

            Txt {
                text: Theme.rice.clockStyle === "tactical"
                    ? `[ PHOS · ${Qt.formatDateTime(Shell.now, "yyyy.MM.dd")} ]`
                    : Shell.now.toLocaleDateString(Qt.locale(), "dddd, d. MMMM")
                font.pixelSize: Theme.rice.clockStyle === "tactical" ? Theme.fontBody : Theme.fontTitle + 2
                color: Theme.textMuted
            }

            RowLayout {
                Layout.topMargin: 10
                spacing: 10
                visible: Weather.ready || Media.active

                Pill {
                    visible: Weather.ready
                    Icon { name: Weather.icon; size: 20; color: Theme.accentInk }
                    Txt { text: `${Math.round(Weather.temperature)}°  ${Weather.condition}` }
                }

                Pill {
                    visible: Media.active

                    ClippingRectangle {
                        Layout.preferredWidth: 24
                        Layout.preferredHeight: 24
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
                        Layout.maximumWidth: 240
                        text: [Media.player?.trackTitle, Media.player?.trackArtist].filter(Boolean).join("  ·  ")
                    }

                    IconButton {
                        implicitWidth: 26
                        implicitHeight: 26
                        icon: Media.player?.isPlaying ? "pause" : "play_arrow"
                        filled: true
                        onClicked: Media.player?.togglePlaying()
                    }
                }
            }
        }
    }

    component Pill: Box {
        default property alias content: row.data

        implicitWidth: row.implicitWidth + 24
        implicitHeight: 38
        radius: Theme.radiusFull
        color: Theme.surfaceHigh
        border.width: Theme.borderWidth
        border.color: Theme.outline

        RowLayout {
            id: row
            anchors.centerIn: parent
            spacing: 8
        }
    }
}
