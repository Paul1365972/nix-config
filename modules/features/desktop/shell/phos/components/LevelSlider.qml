import QtQuick
import qs.theme

Item {
    id: root

    property real value: 0
    property real maximum: 1
    property string icon
    property bool muted: false

    signal moved(real value)
    signal iconClicked

    implicitHeight: 44
    implicitWidth: 240

    readonly property real fraction: Math.max(0, Math.min(1, value / maximum))

    Box {
        id: track

        anchors.fill: parent
        radius: height / 2
        color: Theme.surfaceHigh
        clip: true

        Box {
            width: Math.max(track.height, track.width * root.fraction)
            height: parent.height
            radius: height / 2
            color: root.muted ? Theme.textFaint : Theme.accent

            Behavior on width {
                enabled: !area.pressed
                NumberAnimation {
                    duration: Theme.duration
                    easing.type: Easing.OutCubic
                }
            }
        }
    }

    MouseArea {
        id: area

        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor

        function update(mouseX: real): void {
            root.moved(Math.max(0, Math.min(1, mouseX / width)) * root.maximum);
        }

        onPressed: mouse => update(mouse.x)
        onPositionChanged: mouse => {
            if (pressed)
                update(mouse.x);
        }
        onWheel: wheel => root.moved(Math.max(0, Math.min(root.maximum, root.value + (wheel.angleDelta.y > 0 ? 0.05 : -0.05))))
    }

    IconButton {
        anchors.left: parent.left
        anchors.leftMargin: 5
        anchors.verticalCenter: parent.verticalCenter
        icon: root.icon
        filled: true
        iconSize: 20
        iconColor: root.muted ? Theme.text : Theme.onAccent
        onClicked: root.iconClicked()
    }
}
