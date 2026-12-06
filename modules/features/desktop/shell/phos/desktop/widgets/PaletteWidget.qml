pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import qs.theme
import qs.services
import qs.components

WidgetCard {
    id: root

    readonly property var swatches: [
        { label: "DEEP", color: Theme.barSurface, lightInk: true },
        { label: "POP", color: Theme.accent, lightInk: false },
        { label: "SKY", color: Theme.secondary, lightInk: false },
        { label: "ROSE", color: Theme.bannerTint, lightInk: false },
        { label: "LILAC", color: Theme.bannerSecondary, lightInk: false }
    ]

    function hexLabel(colorValue: color): string {
        return colorValue.toString().slice(1, 7).toUpperCase();
    }

    implicitWidth: 300
    implicitHeight: column.implicitHeight + 22

    ColumnLayout {
        id: column
        anchors { fill: parent; margins: 12 }
        spacing: 8

        RowLayout {
            Layout.fillWidth: true
            spacing: 6

            Icon { name: "palette"; size: 17; color: Theme.accentInk }
            Txt { Layout.fillWidth: true; text: Theme.rice.key === "sekaipop" ? Theme.sekaiGroup.name : "Palette"; font.weight: Font.ExtraBold }

            Clickable {
                implicitWidth: 74
                implicitHeight: 24
                radius: 999
                restColor: Theme.bannerTint
                showBorder: true
                onClicked: Shell.openEdit(Shell.focusedScreen, "theme")

                Txt {
                    anchors.centerIn: parent
                    text: "Themes"
                    font.pixelSize: 10
                    font.weight: Font.ExtraBold
                    color: root.bannerInk
                }
            }
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 6

            Repeater {
                model: root.swatches

                Rectangle {
                    id: swatch
                    required property var modelData
                    Layout.fillWidth: true
                    implicitHeight: 52
                    radius: 10
                    color: modelData.color
                    border.width: 2
                    border.color: Theme.frame

                    Txt {
                        anchors.centerIn: parent
                        text: root.hexLabel(swatch.modelData.color)
                        font.pixelSize: 9
                        font.weight: Font.ExtraBold
                        color: swatch.modelData.lightInk ? "#ffffff" : root.bannerInk
                    }
                }
            }
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 6

            Clickable {
                Layout.fillWidth: true
                implicitHeight: 28
                radius: 999
                restColor: Theme.surfaceHigh
                highlighted: Settings.accentFromWallpaper && Wallpapers.usingImage
                showBorder: true
                onClicked: Settings.accentFromWallpaper = !Settings.accentFromWallpaper

                Txt {
                    anchors.centerIn: parent
                    text: Settings.accentFromWallpaper ? "Wall Tint: On" : "Wall Tint: Off"
                    font.pixelSize: 10
                    font.weight: Font.ExtraBold
                    color: parent.highlighted ? Theme.accentText : Theme.text
                }
            }

            Clickable {
                implicitWidth: 96
                implicitHeight: 28
                radius: 999
                restColor: root.pillFill
                onClicked: Settings.wallpaperTransition = Settings.wallpaperTransition === "scan" ? "contagion" : "scan"

                Txt {
                    anchors.centerIn: parent
                    text: `FX: ${Settings.wallpaperTransition === "scan" ? "Scan" : "Colony"}`
                    font.pixelSize: 10
                    font.weight: Font.ExtraBold
                    color: root.pillInk
                }
            }
        }
    }
}
