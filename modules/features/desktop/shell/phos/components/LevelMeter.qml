import QtQuick
import qs.theme

Rectangle {
    id: track
    required property real fraction
    required property color tint
    property bool instant: false

    implicitHeight: Theme.spring ? 16 : Theme.precise ? 10 : 7
    radius: Theme.radiusFull
    color: Qt.alpha(Theme.text, 0.2)

    Rectangle {
        width: parent.width * Math.min(1, Math.max(0, track.fraction))
        height: parent.height
        radius: parent.radius
        color: track.tint
        Behavior on width { enabled: !track.instant; NumberAnimation { duration: Theme.durationFast } }
    }

    Repeater {
        model: Theme.precise ? 19 : 0
        Rectangle {
            required property int index
            x: Math.round(track.width * (index + 1) / 20)
            width: 2
            height: track.height
            color: Theme.surface
        }
    }
}
