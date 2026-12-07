import QtQuick
import qs.theme

Rectangle {
    id: root

    property real fraction: 0
    property color fill: Theme.accentInk
    property color track: Theme.surfaceHigh
    property int glide: Theme.durationSlow
    property int curve: Easing.OutCubic

    implicitHeight: 8
    radius: Theme.radiusFull
    color: track
    border.width: Theme.borderWidth > 1 ? 1 : 0
    border.color: Theme.frame

    Rectangle {
        width: Math.max(root.fraction > 0 ? height : 0, parent.width * Math.min(1, root.fraction))
        height: parent.height
        radius: parent.radius
        color: root.fill

        Behavior on width { NumberAnimation { duration: root.glide; easing.type: root.curve } }
    }
}
