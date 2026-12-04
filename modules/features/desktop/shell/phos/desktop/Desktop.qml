pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets
import qs.theme
import qs.services
import qs.components

PanelWindow {
    id: root

    required property ShellScreen modelData

    screen: modelData
    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }
    exclusionMode: ExclusionMode.Ignore
    color: Theme.background
    WlrLayershell.layer: WlrLayer.Background
    WlrLayershell.namespace: "phos-wallpaper"

    GlowWallpaper {
        anchors.fill: parent
        opacity: Wallpapers.usingImage && picture.status === Image.Ready ? 0 : 1

        Behavior on opacity {
            NumberAnimation {
                duration: Theme.durationSlow
            }
        }
    }

    Image {
        id: picture

        anchors.fill: parent
        source: Wallpapers.source
        sourceSize.width: root.screen.width * root.screen.devicePixelRatio
        sourceSize.height: root.screen.height * root.screen.devicePixelRatio
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        opacity: status === Image.Ready ? 1 : 0

        Behavior on opacity {
            NumberAnimation {
                duration: Theme.durationSlow
            }
        }
    }

    readonly property color ink: Wallpapers.usingImage || Theme.dark ? "#ffffff" : Theme.text
    readonly property color inkShadow: Wallpapers.usingImage || Theme.dark ? Qt.alpha("#000000", 0.25) : "transparent"

    SystemClock {
        id: clock

        precision: SystemClock.Minutes
    }

    ColumnLayout {
        anchors.left: parent.left
        anchors.bottom: parent.bottom
        anchors.leftMargin: 72
        anchors.bottomMargin: 80
        spacing: 4

        Txt {
            text: Qt.formatDateTime(clock.date, "HH:mm")
            font.pixelSize: Theme.fontDisplay + 24
            font.weight: Font.Light
            color: root.ink
            style: Text.Raised
            styleColor: root.inkShadow
        }

        Txt {
            text: Qt.formatDateTime(clock.date, "dddd, d MMMM")
            font.pixelSize: Theme.fontTitle + 6
            color: Qt.alpha(root.ink, 0.9)
            style: Text.Raised
            styleColor: root.inkShadow
        }

        RowLayout {
            Layout.topMargin: 14
            spacing: 12

            Pill {
                visible: Weather.ready

                Icon {
                    name: Weather.icon
                    size: 22
                    color: Theme.accent
                }

                Txt {
                    text: `${Math.round(Weather.temperature)}°  ${Weather.condition}`
                }
            }

            Pill {
                visible: Media.active

                ClippingRectangle {
                    Layout.preferredWidth: 26
                    Layout.preferredHeight: 26
                    radius: 8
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
                    text: [Media.player?.trackTitle, Media.player?.trackArtist].filter(part => part).join("  ·  ")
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
        radius: height / 2
        color: Theme.panel

        RowLayout {
            id: row

            anchors.centerIn: parent
            spacing: 10
        }
    }
}
