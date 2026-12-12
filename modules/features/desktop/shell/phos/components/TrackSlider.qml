import QtQuick
import qs.theme

MouseArea {
    id: area

    property real value: 0
    property string label
    property string description
    property bool deferred: false
    property color tint: Theme.accentInk
    property real increment: 0.05
    readonly property real fraction: Math.max(0, Math.min(1, deferred && pressed ? mouseX / width : value))
    signal moved(real value)

    implicitHeight: 34
    cursorShape: Qt.PointingHandCursor
    activeFocusOnTab: true
    Accessible.role: Accessible.Slider
    Accessible.name: area.label
    Accessible.description: description
    Accessible.onIncreaseAction: step(1)
    Accessible.onDecreaseAction: step(-1)

    function step(direction: int): void {
        area.moved(Math.max(0, Math.min(1, area.fraction + direction * increment)));
    }

    function update(mouseX: real): void {
        area.moved(Math.max(0, Math.min(1, mouseX / width)));
    }

    onPressed: mouse => { if (!deferred) update(mouse.x); }
    onReleased: mouse => { if (deferred) update(mouse.x); }
    onPositionChanged: mouse => { if (pressed && !deferred) update(mouse.x); }
    onWheel: wheel => step(wheel.angleDelta.y > 0 ? 1 : -1)
    Keys.onLeftPressed: step(-1)
    Keys.onRightPressed: step(1)
    Keys.onPressed: event => {
        if (event.key === Qt.Key_Home || event.key === Qt.Key_End) {
            area.moved(event.key === Qt.Key_Home ? 0 : 1);
            event.accepted = true;
        }
    }

    Rectangle {
        id: track
        anchors.verticalCenter: parent.verticalCenter
        width: parent.width
        height: Theme.spring ? 16 : Theme.precise ? 10 : 7
        radius: Theme.radiusFull
        color: Qt.alpha(Theme.text, 0.2)

        Rectangle {
            width: parent.width * area.fraction
            height: parent.height
            radius: parent.radius
            color: area.tint
            Behavior on width { enabled: !area.pressed; NumberAnimation { duration: Theme.durationFast } }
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

        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            x: Math.round((parent.width - width) * area.fraction)
            width: Theme.precise ? 4 : height
            height: area.activeFocus || area.pressed ? 20 : 15
            radius: Theme.radiusFull
            color: area.activeFocus ? area.tint : Theme.text
            border.width: 1
            border.color: Theme.surface
        }
    }
}
