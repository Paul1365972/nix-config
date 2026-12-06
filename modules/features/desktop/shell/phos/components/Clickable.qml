import QtQuick
import qs.theme

MouseArea {
    id: root

    property real radius: Theme.radiusFull
    property bool highlighted: false
    property color highlightColor: Theme.accent
    property color restColor: "transparent"
    property bool tactileShadow: false
    property bool showBorder: false

    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor

    readonly property int shadowOffset: tactileShadow && Theme.hardShadow > 0 ? Math.min(3, Theme.hardShadow) : 0
    readonly property real pressShift: pressed && shadowOffset > 0 ? shadowOffset : 0

    Rectangle {
        visible: root.shadowOffset > 0
        x: Theme.rice.key === "sekaipop" ? 0 : root.shadowOffset
        y: root.shadowOffset
        width: parent.width
        height: parent.height
        radius: root.radius
        color: Theme.shadowColor
        z: -2
    }

    Box {
        x: Theme.rice.key === "sekaipop" ? 0 : root.pressShift
        y: root.pressShift
        width: parent.width
        height: parent.height
        radius: root.radius
        color: root.highlighted ? root.highlightColor : root.pressed ? Theme.pressed : root.containsMouse ? Theme.hover : root.restColor
        border.width: root.showBorder || root.shadowOffset > 0 ? Theme.borderWidth : 0
        border.color: Theme.frame
        visible: color.a > 0 || border.width > 0
        scale: root.pressed && root.shadowOffset === 0 ? 0.96 : 1
        z: -1

        Behavior on x { NumberAnimation { duration: 75; easing.type: Easing.OutCubic } }
        Behavior on y { NumberAnimation { duration: 75; easing.type: Easing.OutCubic } }
        Behavior on radius { NumberAnimation { duration: Theme.duration; easing.type: Easing.OutBack; easing.overshoot: 1.2 } }
        Behavior on scale { NumberAnimation { duration: Theme.durationFast; easing.type: Easing.OutCubic } }
    }
}
