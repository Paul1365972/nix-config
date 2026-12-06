import QtQuick
import qs.theme

Box {
    id: root

    radius: Theme.radiusLarge
    color: Theme.panel
    border.width: Theme.borderWidth
    border.color: Theme.frame

    Rectangle {
        visible: Theme.hardShadow > 0
        x: Theme.rice.key === "sekaipop" ? 0 : Theme.hardShadow
        y: Theme.hardShadow
        width: parent.width
        height: parent.height
        radius: root.radius
        color: Theme.shadowColor
        z: -2
    }

    Rectangle {
        visible: Theme.surfaceGlow
        anchors {
            left: parent.left
            right: parent.right
            top: parent.top
            leftMargin: Math.max(8, root.radius)
            rightMargin: Math.max(8, root.radius)
            topMargin: 1
        }
        height: 1
        color: Qt.alpha("#ffffff", 0.14)
    }
}
