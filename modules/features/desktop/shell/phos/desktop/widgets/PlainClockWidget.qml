import QtQuick
import QtQuick.Layouts
import Quickshell.Widgets
import qs.theme
import qs.services
import qs.components
import ".."

Card {
    id: root

    Subscription { active: root.host.exposed && root.host.options.weather; onAdjust: delta => Weather.readers += delta }

    required property WidgetHost host

    readonly property bool tactical: host.face === "tactical"
    readonly property bool showsWeather: host.options.weather && Weather.ready
    readonly property bool showsMedia: host.options.media && Media.active

    implicitWidth: Math.max(320, column.implicitWidth + 44)
    implicitHeight: column.implicitHeight + 36

    ColumnLayout {
        id: column
        anchors { left: parent.left; top: parent.top; leftMargin: 22; topMargin: 18 }
        spacing: 4

        Readout {
            text: Qt.formatDateTime(Shell.now, "HH:mm")
            horizontalAlignment: Text.AlignLeft
            font.family: Theme.displayFamily
            font.pixelSize: Math.round(Theme.fontDisplay * 0.84)
            font.weight: Theme.look.displayWeight
            color: Theme.text
        }

        Txt {
            text: root.tactical
                ? `[ PHOS · ${Qt.formatDateTime(Shell.now, "yyyy.MM.dd")} ]`
                : Shell.now.toLocaleDateString(Qt.locale(), "dddd, d. MMMM")
            font.pixelSize: root.tactical ? Theme.fontBody : Theme.fontTitle + 2
            color: Theme.textMuted
        }

        RowLayout {
            Layout.topMargin: 8
            spacing: 10
            visible: root.showsWeather || root.showsMedia

            Box {
                visible: root.showsWeather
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
                visible: root.showsMedia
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
