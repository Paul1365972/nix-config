import QtQuick
import qs.theme

Box {
    id: root

    property bool elevated: true

    radius: Theme.radiusLarge
    color: Theme.panel
    border.width: Theme.borderWidth
    border.color: Theme.frame

    Rectangle {
        visible: root.elevated && Theme.hardShadow > 0
        x: Theme.shadowDx
        y: Theme.shadowDy
        width: parent.width
        height: parent.height
        radius: root.radius
        color: Theme.shadowColor
        z: -2
    }

    Rectangle {
        visible: root.elevated && Theme.surfaceGlow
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
