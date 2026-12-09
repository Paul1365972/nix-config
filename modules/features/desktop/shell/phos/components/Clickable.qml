import QtQuick
import qs.theme

MouseArea {
    id: root

    property real radius: Theme.radiusFull
    property bool pill: false
    property bool highlighted: false
    property color highlightColor: Theme.accent
    property color restColor: "transparent"
    property bool tactileShadow: false
    property bool showBorder: false
    default property alias content: cap.data

    readonly property bool lifted: tactileShadow && Theme.hardShadow > 0
    readonly property real effectiveRadius: {
        const half = Math.min(width, height) / 2;
        const rest = Math.max(0, Math.min(radius, half));
        return rest + (half - rest) * cap.roundness;
    }

    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor

    Rectangle {
        visible: root.lifted
        x: Theme.shadowDx
        y: Theme.shadowDy
        width: root.width
        height: root.height
        radius: root.effectiveRadius
        color: Theme.shadowColor
    }

    Item {
        id: cap

        property real roundness: root.pill ? 1 : 0

        width: root.width
        height: root.height
        x: root.pressed && root.lifted ? Theme.shadowDx : 0
        y: root.pressed && root.lifted ? Theme.shadowDy : 0
        scale: root.pressed && !root.lifted ? 0.96 : 1

        Behavior on x { NumberAnimation { duration: 75; easing.type: Easing.OutCubic } }
        Behavior on y { NumberAnimation { duration: 75; easing.type: Easing.OutCubic } }
        Behavior on scale { NumberAnimation { duration: Theme.durationFast; easing.type: Easing.OutCubic } }
        Behavior on roundness { NumberAnimation { duration: Theme.duration; easing.type: Easing.OutCubic } }

        Box {
            anchors.fill: parent
            radius: root.effectiveRadius
            color: {
                if (root.highlighted)
                    return root.highlightColor;
                if (root.restColor.a > 0) {
                    if (root.pressed)
                        return Qt.tint(root.restColor, Theme.pressed);
                    if (root.containsMouse)
                        return Qt.tint(root.restColor, Theme.hover);
                    return root.restColor;
                }
                return root.pressed ? Theme.pressed : root.containsMouse ? Theme.hover : "transparent";
            }
            border.width: root.showBorder || root.lifted ? Theme.borderWidth : 0
            border.color: Theme.frame
            visible: color.a > 0 || border.width > 0
        }
    }
}
