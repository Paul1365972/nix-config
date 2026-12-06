import QtQuick
import qs.theme

Item {
    id: root

    property real value: 0
    property string icon
    property bool muted: false

    signal moved(real value)
    signal iconClicked

    implicitHeight: area.pressed && Theme.hardShadow === 0 ? 48 : 44
    implicitWidth: 240

    Behavior on implicitHeight { NumberAnimation { duration: Theme.durationFast; easing.type: Easing.OutCubic } }

    readonly property real fraction: Math.max(0, Math.min(1, value))

    Box {
        id: track
        anchors.fill: parent
        radius: Theme.radiusFull
        color: Theme.surfaceHigh
        border.width: Theme.borderWidth > 1 ? Theme.borderWidth : 0
        border.color: Theme.frame
        clip: true

        Box {
            width: Math.max(track.height, track.width * root.fraction)
            height: parent.height
            radius: Theme.radiusFull
            color: root.muted ? Theme.textFaint : Theme.accent
            border.width: Theme.borderWidth > 1 ? 1.5 : 0
            border.color: Theme.frame

            Behavior on width {
                enabled: !area.pressed
                NumberAnimation { duration: Theme.duration; easing.type: Easing.OutCubic }
            }
        }
    }

    MouseArea {
        id: area
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor

        function update(mouseX: real): void {
            root.moved(Math.max(0, Math.min(1, mouseX / width)));
        }

        onPressed: mouse => update(mouse.x)
        onPositionChanged: mouse => { if (pressed) update(mouse.x); }
        onWheel: wheel => root.moved(Math.max(0, Math.min(1, root.value + (wheel.angleDelta.y > 0 ? 0.05 : -0.05))))
    }

    IconButton {
        anchors { left: parent.left; leftMargin: 5; verticalCenter: parent.verticalCenter }
        icon: root.icon
        filled: true
        iconSize: 20
        iconColor: root.muted ? Theme.text : Theme.accentText
        onClicked: root.iconClicked()
    }
}
