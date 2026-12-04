import QtQuick
import qs.theme

MouseArea {
    id: root

    property real radius: height / 2
    property bool highlighted: false
    property color highlightColor: Theme.accent
    property color restColor: "transparent"

    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton

    Box {
        anchors.fill: parent
        radius: root.radius
        color: root.highlighted ? root.highlightColor : root.pressed ? Theme.pressed : root.containsMouse ? Theme.hover : root.restColor
        scale: root.pressed ? 0.96 : 1
        z: -1

        Behavior on scale {
            NumberAnimation {
                duration: Theme.durationFast
                easing.type: Easing.OutCubic
            }
        }
    }
}
