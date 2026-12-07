pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets
import qs.theme
import qs.services
import qs.components

Item {
    id: root

    required property ShellScreen screen
    property bool preview: false
    property bool receiving: false
    property real popoutLift: 0

    readonly property var heldOpenBy: ["media", "timer"]
    readonly property bool engaged: heldOpenBy.some(panel => Shell.isOpen(panel, screen))
    readonly property var shortcuts: [
        { icon: "search", panel: "launcher" },
        { icon: "folder", command: ["uwsm", "app", "--", "org.gnome.Nautilus.desktop"] },
        { icon: "content_paste", panel: "clipboard" },
        { icon: "palette", panel: "wallpapers" },
        { icon: "tune", edit: "presets" },
        { icon: "terminal", command: ["uwsm", "app", "--", "kitty"] },
        { icon: "public", command: ["uwsm", "app", "--", "google-chrome-stable"] }
    ]

    implicitWidth: pill.implicitWidth
    implicitHeight: 54

    Rectangle {
        visible: Theme.hardShadow > 0
        x: 0
        y: Theme.hardShadow
        width: pill.width
        height: pill.height
        radius: Theme.radiusFull
        color: Theme.shadowColor
    }

    Box {
        id: pill
        implicitWidth: row.implicitWidth + 24
        implicitHeight: 50
        radius: Theme.radiusFull
        color: Theme.barSurface
        border.width: Theme.borderWidth
        border.color: root.receiving ? Theme.accent : Theme.barFrame

        RowLayout {
            id: row
            anchors.centerIn: parent
            spacing: 6

            Repeater {
                model: root.shortcuts

                DockTool {
                    required property var modelData

                    dock: root
                    icon: modelData.icon
                    panel: modelData.panel ?? ""
                    onClicked: {
                        if (modelData.panel)
                            Shell.toggle(modelData.panel, root.screen);
                        else if (modelData.edit)
                            Shell.openEdit(root.screen, modelData.edit);
                        else
                            Quickshell.execDetached(modelData.command);
                    }
                }
            }

            Divider {}

            TimerTool {
                dock: root
                onClicked: Shell.toggle(panel, root.screen)
            }

            DockTool {
                dock: root
                icon: "shelves"
                lit: Shelf.open || root.receiving
                badge: Shelf.count
                onClicked: Shelf.open = !Shelf.open
            }

            Divider {
                visible: Media.active
            }

            DockTool {
                id: media
                visible: Media.active
                dock: root
                panel: "media"
                onClicked: Shell.toggle(panel, root.screen)

                ClippingRectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    width: 24
                    height: 24
                    radius: 12
                    color: Theme.surfaceHigh

                    Image {
                        anchors.fill: parent
                        source: Media.player?.trackArtUrl ?? ""
                        sourceSize: Qt.size(48, 48)
                        fillMode: Image.PreserveAspectCrop
                        asynchronous: true
                    }
                }

                Txt {
                    anchors.verticalCenter: parent.verticalCenter
                    width: Math.min(implicitWidth, 120)
                    text: Media.player?.trackTitle ?? ""
                    font.pixelSize: Theme.fontSmall
                    font.weight: Font.Bold
                    color: media.ink
                }

                IconButton {
                    anchors.verticalCenter: parent.verticalCenter
                    implicitWidth: 24
                    implicitHeight: 24
                    icon: Media.player?.isPlaying ? "pause" : "play_arrow"
                    iconSize: 16
                    iconColor: media.lit ? Theme.accentText : Theme.accent
                    enabled: !root.preview
                    onClicked: Media.player?.togglePlaying()
                }
            }
        }
    }

    component Divider: Rectangle {
        implicitWidth: 1.5
        implicitHeight: 22
        color: Qt.alpha(Theme.barText, 0.2)
    }
}
