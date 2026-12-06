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
    property var registerAnchor: null

    readonly property var shortcuts: [
        { icon: "search", tip: "Launcher", panel: "launcher" },
        { icon: "folder", tip: "Files", command: ["uwsm", "app", "--", "org.gnome.Nautilus.desktop"] },
        { icon: "content_paste", tip: "Clipboard", panel: "clipboard" },
        { icon: "palette", tip: "Wallpapers", panel: "wallpapers" },
        { icon: "tune", tip: "Edit Desktop", edit: "presets" },
        { icon: "terminal", tip: "Terminal", command: ["uwsm", "app", "--", "kitty"] },
        { icon: "public", tip: "Browser", command: ["uwsm", "app", "--", "google-chrome-stable"] }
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
        border.color: Theme.barFrame

        RowLayout {
            id: row
            anchors.centerIn: parent
            spacing: 6

            Repeater {
                model: root.shortcuts

                Clickable {
                    id: button
                    required property var modelData
                    readonly property bool isOpen: modelData.panel !== undefined && Shell.isOpen(modelData.panel, root.screen)

                    implicitWidth: 36
                    implicitHeight: 36
                    radius: Theme.radiusFull
                    highlighted: isOpen
                    restColor: Qt.alpha("#ffffff", 0.08)
                    enabled: !root.preview
                    hoverEnabled: !root.preview
                    onClicked: {
                        if (modelData.panel)
                            Shell.toggle(modelData.panel, root.screen);
                        else if (modelData.edit)
                            Shell.openEdit(root.screen, modelData.edit);
                        else if (modelData.command)
                            Quickshell.execDetached(modelData.command);
                    }

                    Icon {
                        anchors.centerIn: parent
                        name: button.modelData.icon
                        size: 19
                        filled: button.isOpen
                        color: button.isOpen ? Theme.accentText : Theme.barText
                    }
                }
            }

            Rectangle {
                visible: Media.active
                implicitWidth: 1.5
                implicitHeight: 22
                color: Qt.alpha(Theme.barText, 0.2)
            }

            Clickable {
                id: mediaMini
                visible: Media.active
                implicitWidth: mediaRow.implicitWidth + 14
                implicitHeight: 36
                radius: Theme.radiusFull
                restColor: Qt.alpha("#ffffff", 0.1)
                highlighted: Shell.isOpen("media", root.screen)
                enabled: !root.preview
                hoverEnabled: !root.preview
                onClicked: {
                    if (root.registerAnchor)
                        root.registerAnchor("media", mediaMini);
                    Shell.toggle("media", root.screen);
                }

                RowLayout {
                    id: mediaRow
                    anchors.centerIn: parent
                    spacing: 7

                    ClippingRectangle {
                        Layout.preferredWidth: 24
                        Layout.preferredHeight: 24
                        radius: 12
                        color: Theme.surfaceHigh

                        Image {
                            anchors.fill: parent
                            source: Media.player?.trackArtUrl ?? ""
                            fillMode: Image.PreserveAspectCrop
                            asynchronous: true
                        }
                    }

                    Txt {
                        Layout.maximumWidth: 120
                        text: Media.player?.trackTitle ?? ""
                        font.pixelSize: Theme.fontSmall
                        font.weight: Font.Bold
                        color: mediaMini.highlighted ? Theme.accentText : Theme.barText
                    }

                    IconButton {
                        implicitWidth: 24
                        implicitHeight: 24
                        icon: Media.player?.isPlaying ? "pause" : "play_arrow"
                        iconSize: 16
                        iconColor: mediaMini.highlighted ? Theme.accentText : Theme.accent
                        enabled: !root.preview
                        onClicked: Media.player?.togglePlaying()
                    }
                }
            }
        }
    }
}
