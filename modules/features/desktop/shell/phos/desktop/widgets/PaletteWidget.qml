pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import qs.theme
import qs.services
import qs.components
import ".."

WidgetCard {
    id: root

    readonly property var swatches: [Theme.barSurface, Theme.accent, Theme.secondary, Theme.bannerTint, Theme.bannerSecondary]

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
            Txt { Layout.fillWidth: true; text: Theme.look.paletteTitle; font.weight: Font.ExtraBold }

            Clickable {
                implicitWidth: 74
                implicitHeight: 24
                radius: 999
                restColor: Theme.bannerTint
                showBorder: true
                onClicked: Shell.openEdit(Shell.focusedScreen, "style")

                Txt {
                    anchors.centerIn: parent
                    text: "Palettes"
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
                    readonly property bool pale: color.r * 0.299 + color.g * 0.587 + color.b * 0.114 > 0.55
                    Layout.fillWidth: true
                    implicitHeight: 52
                    radius: 10
                    color: modelData
                    border.width: 2
                    border.color: Theme.frame

                    Txt {
                        anchors.centerIn: parent
                        text: root.hexLabel(swatch.color)
                        font.pixelSize: 9
                        font.weight: Font.ExtraBold
                        color: swatch.pale ? "#161616" : "#ffffff"
                    }
                }
            }
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 6

            Clickable {
                id: tint
                Layout.fillWidth: true
                implicitHeight: 28
                radius: 999
                restColor: Theme.surfaceHigh
                highlighted: Look.accentFromWallpaper && Wallpapers.usingImage
                showBorder: true
                onClicked: Look.setAccentFromWallpaper(!Look.accentFromWallpaper)

                Txt {
                    anchors.centerIn: parent
                    text: Look.accentFromWallpaper ? "Wall Tint: On" : "Wall Tint: Off"
                    font.pixelSize: 10
                    font.weight: Font.ExtraBold
                    color: tint.highlighted ? Theme.accentText : Theme.text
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
