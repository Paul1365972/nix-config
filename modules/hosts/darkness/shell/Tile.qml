import QtQuick

Rectangle {
    id: root

    required property string icon
    required property string label
    property string detail

    readonly property bool highlighted: Desk.keyboard ? activeFocus : area.containsMouse

    readonly property var steps: ({
        [Qt.Key_Left]: Qt.point(-1, 0),
        [Qt.Key_Right]: Qt.point(1, 0),
        [Qt.Key_Up]: Qt.point(0, -1),
        [Qt.Key_Down]: Qt.point(0, 1)
    })

    signal triggered
    signal stepped(step: point)

    implicitHeight: 120
    radius: 10
    color: highlighted ? Theme.crimson : Theme.deep
    activeFocusOnTab: true

    Keys.onPressed: event => {
        const step = steps[event.key];
        const confirms = [Qt.Key_Return, Qt.Key_Enter, Qt.Key_Space].includes(event.key);
        if (!step && !confirms)
            return;
        event.accepted = true;
        if (!Desk.keyboard)
            Desk.keyboard = true;
        else if (step)
            stepped(step);
        else
            triggered();
    }

    Icon {
        id: glyph

        anchors { left: parent.left; top: parent.top; margins: 14 }
        text: root.icon
        size: 32
        color: root.highlighted ? Theme.cream : Theme.gold
    }

    Label {
        anchors { right: parent.right; rightMargin: 14; verticalCenter: glyph.verticalCenter }
        text: root.detail
        color: root.highlighted ? Theme.cream : Theme.muted
        font.pixelSize: 14
        font.weight: Font.DemiBold
    }

    Label {
        anchors { left: parent.left; right: parent.right; bottom: parent.bottom; margins: 14 }
        text: root.label
        font.pixelSize: 18
        wrapMode: Text.Wrap
        maximumLineCount: 2
    }

    MouseArea {
        id: area

        anchors.fill: parent
        hoverEnabled: true
        onPositionChanged: mouse => {
            if (Desk.pointerMoved(mapToItem(null, mouse.x, mouse.y)))
                root.forceActiveFocus();
        }
        onClicked: root.triggered()
    }
}
