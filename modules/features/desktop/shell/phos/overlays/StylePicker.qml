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

            Section { text: "Rice" }

            RowLayout {
                Layout.fillWidth: true
                spacing: 12

                Repeater {
                    model: Theme.rices

                    Thumbnail {
                        id: card
                        required property var modelData
                        readonly property real ratio: width / 1600

                        Layout.fillWidth: true
                        implicitHeight: width * 0.56 + 44
                        selected: modelData.key === Theme.rice.key
                        label: modelData.name
                        caption: modelData.mood
                        onClicked: Settings.rice = modelData.key

                        Backdrop { anchors.fill: parent; rice: card.modelData }

                        Rectangle {
                            readonly property real inset: card.modelData.barFloating ? 8 * card.ratio : 0

                            x: inset
                            y: card.modelData.barBottom ? parent.height - height - inset : inset
                            width: parent.width - inset * 2
                            height: card.modelData.barHeight * card.ratio
                            radius: card.modelData.pills ? height / 2 : 0
                            color: card.modelData.background
                            border.width: 1
                            border.color: card.modelData.frame
                        }

                        Repeater {
                            model: 2

                            Rectangle {
                                required property int index
                                readonly property real gap: card.modelData.gapsOut * card.ratio * 2.5

                                x: parent.width * (0.14 + index * 0.37) + gap / 2
                                y: parent.height * 0.24
                                width: parent.width * 0.35 - gap
                                height: parent.height * 0.5
                                radius: card.modelData.rounding * card.ratio * 2.5
                                color: card.modelData.surface
                                border.width: card.modelData.borderSize > 0 ? 1 : 0
                                border.color: index === 0 ? card.modelData.accent : card.modelData.outline

                                Text {
                                    anchors { left: parent.left; top: parent.top; margins: 10 }
                                    text: "Aa"
                                    color: index === 0 ? card.modelData.accent : card.modelData.text
                                    font.family: index === 0 ? card.modelData.displayFont : card.modelData.font
                                    font.pixelSize: 22
                                }
                            }
                        }
                    }
                }
            }

            RowLayout {
                Layout.fillWidth: true

                Section { Layout.fillWidth: true; text: `Wallpaper for ${Theme.rice.name}` }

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
                            color: accentToggle.highlighted ? Theme.accentText : Theme.textMuted
                        }

                        Txt {
                            text: "Accent from wallpaper"
                            font.pixelSize: Theme.fontSmall + 1
                            color: accentToggle.highlighted ? Theme.accentText : Theme.text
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
                        label: "Drawn"
                        onClicked: Settings.setWallpaper("")

                        Backdrop { anchors.fill: parent }
                    }

                    Repeater {
                        model: Wallpapers.files

                        Thumbnail {
                            id: thumbnail
                            required property string filePath
                            required property string fileName

                            width: grid.tileWidth
                            selected: Wallpapers.path === filePath
                            label: fileName
                            onClicked: Settings.setWallpaper(filePath)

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

                        Rectangle {
                            anchors.fill: parent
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
        property string caption
        default property alias preview: frame.data
        readonly property int footer: caption === "" ? 22 : 44

        implicitHeight: 120
        radius: Theme.radius

        ClippingRectangle {
            id: frame
            anchors { fill: parent; bottomMargin: tile.footer }
            radius: Theme.radius
            color: "transparent"
            border.width: tile.selected ? 3 : 0
            border.color: Theme.accent
        }

        Column {
            anchors { left: parent.left; right: parent.right; bottom: parent.bottom }

            Txt {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                text: tile.label
                color: tile.selected ? Theme.text : Theme.textMuted
                font.pixelSize: tile.caption === "" ? Theme.fontSmall : Theme.fontBody
                font.weight: tile.caption === "" ? Font.Normal : Font.DemiBold
            }

            Txt {
                width: parent.width
                visible: tile.caption !== ""
                horizontalAlignment: Text.AlignHCenter
                text: tile.caption
                color: Theme.textFaint
                font.pixelSize: Theme.fontSmall
            }
        }
    }
}
