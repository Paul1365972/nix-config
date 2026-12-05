pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets
import qs.theme
import qs.services
import qs.components

Overlay {
    name: "style"

    Item {
        focus: true
        Keys.onLeftPressed: Theme.cycle(-1)
        Keys.onRightPressed: Theme.cycle(1)
    }

    Card {
        anchors.centerIn: parent
        width: Math.min(1100, parent.width - 120)
        height: column.implicitHeight + 48
        radius: Theme.radiusLarge + 4

        MouseArea { anchors.fill: parent }

        ColumnLayout {
            id: column
            anchors.fill: parent
            anchors.margins: 24
            spacing: 16

            RowLayout {
                Layout.fillWidth: true
                Txt { Layout.fillWidth: true; text: "Style"; font.pixelSize: Theme.fontHeadline; font.weight: Font.DemiBold }
                IconButton { icon: "close"; onClicked: Shell.active = "" }
            }

            Section { text: "Theme" }

            RowLayout {
                Layout.fillWidth: true
                spacing: 12

                Repeater {
                    model: Theme.schemes

                    Thumbnail {
                        id: card
                        required property var modelData

                        Layout.fillWidth: true
                        selected: modelData.key === Theme.scheme.key
                        label: modelData.name
                        onClicked: Settings.theme = modelData.key

                        GlowWallpaper { anchors.fill: parent; scheme: card.modelData }

                        Rectangle {
                            anchors.centerIn: parent
                            width: 24
                            height: width
                            radius: width / 2
                            color: card.modelData.accent
                            border.color: card.modelData.background
                        }
                    }
                }
            }

            RowLayout {
                Layout.fillWidth: true

                Section { Layout.fillWidth: true; text: "Wallpaper" }

                Clickable {
                    id: accentToggle
                    enabled: Wallpapers.usingImage
                    opacity: enabled ? 1 : 0.4
                    implicitWidth: accentChip.implicitWidth + 24
                    implicitHeight: 32
                    restColor: Theme.surfaceHigh
                    highlighted: enabled && Settings.accentFromWallpaper
                    onClicked: Settings.accentFromWallpaper = !Settings.accentFromWallpaper

                    RowLayout {
                        id: accentChip
                        anchors.centerIn: parent
                        spacing: 6

                        Icon {
                            name: "colorize"
                            size: 16
                            color: accentToggle.highlighted ? Theme.onAccent : Theme.textMuted
                        }

                        Txt {
                            text: "Accent from wallpaper"
                            font.pixelSize: Theme.fontSmall + 1
                            color: accentToggle.highlighted ? Theme.onAccent : Theme.text
                        }
                    }
                }
            }

            Flickable {
                Layout.fillWidth: true
                Layout.preferredHeight: Math.min(grid.implicitHeight, 2 * 132 + 12)
                contentHeight: grid.implicitHeight
                clip: true
                boundsBehavior: Flickable.StopAtBounds

                Flow {
                    id: grid
                    readonly property int columns: 5
                    readonly property real tileWidth: (width - spacing * (columns - 1)) / columns

                    width: parent.width
                    spacing: 12

                    Thumbnail {
                        width: grid.tileWidth
                        selected: !Wallpapers.usingImage
                        label: `${Theme.scheme.name} glow`
                        onClicked: Settings.wallpaper = ""

                        GlowWallpaper { anchors.fill: parent }
                    }

                    Repeater {
                        model: Wallpapers.files

                        Thumbnail {
                            id: thumbnail
                            required property string filePath
                            required property string fileName

                            width: grid.tileWidth
                            selected: Settings.wallpaper === filePath
                            label: fileName
                            onClicked: Settings.wallpaper = filePath

                            Image {
                                anchors.fill: parent
                                source: `file://${thumbnail.filePath}`
                                sourceSize.width: 320
                                sourceSize.height: 200
                                fillMode: Image.PreserveAspectCrop
                                asynchronous: true
                            }
                        }
                    }

                    Thumbnail {
                        width: grid.tileWidth
                        label: "Add your own"
                        onClicked: Quickshell.execDetached(["sh", "-c", `mkdir -p "$1" && exec uwsm app -- xdg-open "$1"`, "sh", Wallpapers.directory])

                        Box {
                            anchors.fill: parent
                            radius: 0
                            color: Theme.surfaceHigh
                            Icon { anchors.centerIn: parent; name: "add_photo_alternate"; size: 34; color: Theme.textMuted }
                        }
                    }
                }
            }
        }
    }

    component Section: Txt {
        font.pixelSize: Theme.fontSmall + 1
        font.weight: Font.DemiBold
        font.letterSpacing: 0.6
        color: Theme.textMuted
    }

    component Thumbnail: Clickable {
        id: tile
        property bool selected: false
        property string label
        default property alias preview: frame.data

        implicitHeight: 120
        radius: Theme.radius

        ClippingRectangle {
            id: frame
            anchors { fill: parent; bottomMargin: 22 }
            radius: Theme.radius
            border.width: tile.selected ? 3 : 0
            border.color: Theme.accent
        }

        Txt {
            anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
            horizontalAlignment: Text.AlignHCenter
            text: tile.label
            color: tile.selected ? Theme.text : Theme.textMuted
            font.pixelSize: Theme.fontSmall
        }
    }
}
