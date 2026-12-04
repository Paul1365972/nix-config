pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets
import qs.theme
import qs.services
import qs.components

Overlay {
    id: root

    name: "style"
    onOpened: focusTarget.forceActiveFocus()

    Item {
        id: focusTarget

        focus: true
        Keys.onEscapePressed: Panels.overlay = ""
        Keys.onLeftPressed: Theme.cycle(-1)
        Keys.onRightPressed: Theme.cycle(1)
    }

    Box {
        anchors.centerIn: parent
        width: Math.min(1100, parent.width - 120)
        height: column.implicitHeight + 48
        radius: Theme.radiusLarge + 4
        color: Theme.panel
        border.width: 1
        border.color: Qt.alpha(Theme.outline, 0.9)

        MouseArea {
            anchors.fill: parent
        }

        ColumnLayout {
            id: column

            anchors.fill: parent
            anchors.margins: 24
            spacing: 16

            RowLayout {
                Layout.fillWidth: true

                ColumnLayout {
                    spacing: 2

                    Txt {
                        text: "Style"
                        font.pixelSize: Theme.fontHeadline
                        font.weight: Font.DemiBold
                    }

                    Txt {
                        text: "Themes recolour the shell, borders and terminal. Apps only follow light or dark."
                        color: Theme.textMuted
                    }
                }

                Item {
                    Layout.fillWidth: true
                }

                IconButton {
                    icon: "close"
                    onClicked: Panels.overlay = ""
                }
            }

            Section {
                text: "Theme"
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 12

                Repeater {
                    model: Theme.schemes

                    Clickable {
                        id: card

                        required property Scheme modelData
                        readonly property bool current: modelData.key === Theme.scheme.key

                        Layout.fillWidth: true
                        implicitHeight: preview.height + 62
                        radius: Theme.radius + 4
                        restColor: card.current ? Theme.surfaceHigh : "transparent"
                        onClicked: Settings.theme = modelData.key

                        ClippingRectangle {
                            id: preview

                            x: 8
                            y: 8
                            width: parent.width - 16
                            height: width * 0.62
                            radius: Theme.radius
                            border.width: card.current ? 2 : 1
                            border.color: card.current ? Theme.accent : Theme.outline

                            GlowWallpaper {
                                anchors.fill: parent
                                scheme: card.modelData
                                grain: false
                            }

                            Rectangle {
                                width: parent.width
                                height: 9
                                color: Qt.alpha(card.modelData.background, 0.9)

                                Rectangle {
                                    x: 5
                                    anchors.verticalCenter: parent.verticalCenter
                                    width: 12
                                    height: 4
                                    radius: 2
                                    color: card.modelData.accent
                                }
                            }

                            Rectangle {
                                x: parent.width * 0.12
                                y: parent.height * 0.28
                                width: parent.width * 0.5
                                height: parent.height * 0.6
                                radius: 5
                                color: card.modelData.surface
                                border.width: 1
                                border.color: card.modelData.accent

                                Column {
                                    x: 6
                                    y: 7
                                    spacing: 4

                                    Repeater {
                                        model: [0.7, 0.5, 0.6]

                                        Rectangle {
                                            required property real modelData

                                            width: (parent.parent.width - 12) * modelData
                                            height: 3
                                            radius: 1.5
                                            color: card.modelData.textMuted
                                        }
                                    }
                                }
                            }

                            Rectangle {
                                x: parent.width * 0.66
                                y: parent.height * 0.28
                                width: parent.width * 0.24
                                height: parent.height * 0.6
                                radius: 5
                                color: card.modelData.surface
                            }
                        }

                        ColumnLayout {
                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.top: preview.bottom
                            anchors.margins: 10
                            spacing: 0

                            Txt {
                                Layout.fillWidth: true
                                text: card.modelData.name
                                font.weight: Font.DemiBold
                            }

                            Txt {
                                Layout.fillWidth: true
                                text: card.modelData.tagline
                                color: Theme.textMuted
                                font.pixelSize: Theme.fontSmall
                            }
                        }
                    }
                }
            }

            RowLayout {
                Layout.fillWidth: true

                Section {
                    Layout.fillWidth: true
                    text: "Wallpaper"
                }

                Txt {
                    text: "Accent from wallpaper"
                    color: Wallpapers.usingImage ? Theme.text : Theme.textFaint
                }

                Switch {
                    enabled: Wallpapers.usingImage
                    checked: Settings.accentFromWallpaper
                    onToggled: checked => Settings.accentFromWallpaper = checked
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
                        selected: !Wallpapers.usingImage
                        label: `${Theme.scheme.name} glow`
                        onClicked: Wallpapers.choose("")

                        GlowWallpaper {
                            anchors.fill: parent
                            grain: false
                        }
                    }

                    Repeater {
                        model: Wallpapers.files

                        Thumbnail {
                            id: thumbnail

                            required property string filePath
                            required property string fileName

                            selected: Settings.wallpaper === filePath
                            label: fileName
                            onClicked: Wallpapers.choose(filePath)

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
                        label: "Add your own"
                        onClicked: Quickshell.execDetached(["sh", "-c", `mkdir -p "$1" && exec uwsm app -- xdg-open "$1"`, "sh", Wallpapers.directory])

                        Box {
                            anchors.fill: parent
                            radius: 0
                            color: Theme.surfaceHigh

                            Icon {
                                anchors.centerIn: parent
                                name: "add_photo_alternate"
                                size: 34
                                color: Theme.textMuted
                            }
                        }
                    }
                }
            }

            Txt {
                text: `Put images into ${Wallpapers.directory.replace(Quickshell.env("HOME"), "~")} to see them here.`
                color: Theme.textFaint
                font.pixelSize: Theme.fontSmall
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

        width: grid.tileWidth
        height: 120
        radius: Theme.radius

        ClippingRectangle {
            id: frame

            anchors.fill: parent
            anchors.bottomMargin: 22
            radius: Theme.radius
            border.width: tile.selected ? 3 : 0
            border.color: Theme.accent
        }

        Txt {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            horizontalAlignment: Text.AlignHCenter
            text: tile.label
            color: tile.selected ? Theme.text : Theme.textMuted
            font.pixelSize: Theme.fontSmall
        }
    }
}
