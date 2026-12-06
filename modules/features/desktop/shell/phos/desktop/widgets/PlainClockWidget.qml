import QtQuick
import QtQuick.Layouts
import Quickshell.Widgets
import qs.theme
import qs.services
import qs.components

Card {
    id: root

    implicitWidth: Math.max(320, column.implicitWidth + 44)
    implicitHeight: column.implicitHeight + 36

    ColumnLayout {
        id: column
        anchors { left: parent.left; top: parent.top; leftMargin: 22; topMargin: 18 }
        spacing: 4

        Txt {
            text: Qt.formatDateTime(Shell.now, "HH:mm")
            font.family: Theme.displayFamily
            font.pixelSize: Math.round(Theme.fontDisplay * 0.84)
            font.weight: Theme.look.displayWeight
            color: Theme.text
        }

        Txt {
            text: Theme.look.clockStyle === "tactical"
                ? `[ PHOS · ${Qt.formatDateTime(Shell.now, "yyyy.MM.dd")} ]`
                : Shell.now.toLocaleDateString(Qt.locale(), "dddd, d. MMMM")
            font.pixelSize: Theme.look.clockStyle === "tactical" ? Theme.fontBody : Theme.fontTitle + 2
            color: Theme.textMuted
        }

        RowLayout {
            Layout.topMargin: 8
            spacing: 10
            visible: Weather.ready || Media.active

            Box {
                visible: Weather.ready
                implicitWidth: weatherRow.implicitWidth + 22
                implicitHeight: 34
                radius: Theme.radiusFull
                color: Theme.surfaceHigh
                border.width: Theme.borderWidth
                border.color: Theme.outline

                RowLayout {
                    id: weatherRow
                    anchors.centerIn: parent
                    spacing: 7

                    Icon { name: Weather.icon; size: 18; color: Theme.accentInk }
                    Txt { text: `${Math.round(Weather.temperature)}°  ${Weather.condition}`; font.pixelSize: Theme.fontSmall + 1 }
                }
            }

            Box {
                visible: Media.active
                implicitWidth: mediaRow.implicitWidth + 20
                implicitHeight: 34
                radius: Theme.radiusFull
                color: Theme.surfaceHigh
                border.width: Theme.borderWidth
                border.color: Theme.outline

                RowLayout {
                    id: mediaRow
                    anchors.centerIn: parent
                    spacing: 7

                    ClippingRectangle {
                        Layout.preferredWidth: 22
                        Layout.preferredHeight: 22
                        radius: Theme.radiusSmall
                        color: Theme.surface

                        Image {
                            anchors.fill: parent
                            source: Media.player?.trackArtUrl ?? ""
                            fillMode: Image.PreserveAspectCrop
                            asynchronous: true
                        }
                    }

                    Txt {
                        Layout.maximumWidth: 180
                        text: Media.player?.trackTitle ?? ""
                        font.pixelSize: Theme.fontSmall + 1
                    }

                    IconButton {
                        implicitWidth: 24
                        implicitHeight: 24
                        icon: Media.player?.isPlaying ? "pause" : "play_arrow"
                        filled: true
                        onClicked: Media.player?.togglePlaying()
                    }
                }
            }
        }
    }
}
