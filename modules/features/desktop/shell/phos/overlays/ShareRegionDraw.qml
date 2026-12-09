import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.theme
import qs.components

PanelWindow {
    id: root

    required property bool focused

    property point start
    property point end
    property bool dragging: false

    readonly property real areaX: Math.min(start.x, end.x)
    readonly property real areaY: Math.min(start.y, end.y)
    readonly property real areaWidth: Math.abs(end.x - start.x)
    readonly property real areaHeight: Math.abs(end.y - start.y)
    readonly property color dim: Qt.alpha("#000000", 0.5)

    signal drawn(var area)
    signal abandoned

    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "phos-share-region"
    WlrLayershell.keyboardFocus: focused ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    function clamped(x: real, y: real): point {
        return Qt.point(Math.max(0, Math.min(width, x)), Math.max(0, Math.min(height, y)));
    }

    Rectangle {
        visible: !root.dragging
        anchors.fill: parent
        color: root.dim
    }

    Item {
        visible: root.dragging
        anchors.fill: parent

        Rectangle { x: 0; y: 0; width: parent.width; height: root.areaY; color: root.dim }
        Rectangle { x: 0; y: root.areaY + root.areaHeight; width: parent.width; height: parent.height - y; color: root.dim }
        Rectangle { x: 0; y: root.areaY; width: root.areaX; height: root.areaHeight; color: root.dim }
        Rectangle { x: root.areaX + root.areaWidth; y: root.areaY; width: parent.width - x; height: root.areaHeight; color: root.dim }

        Rectangle {
            x: root.areaX - 2
            y: root.areaY - 2
            width: root.areaWidth + 4
            height: root.areaHeight + 4
            color: "transparent"
            border.width: 2
            border.color: Theme.accent
        }

        Box {
            x: Math.min(root.areaX, parent.width - width - 8)
            y: root.areaY + root.areaHeight + 10 + height < parent.height ? root.areaY + root.areaHeight + 10 : Math.max(8, root.areaY - height - 10)
            width: size.implicitWidth + 20
            height: 28
            radius: Theme.radiusFull
            color: Theme.accent

            Txt {
                id: size
                anchors.centerIn: parent
                text: `${Math.round(root.areaWidth)} × ${Math.round(root.areaHeight)}`
                color: Theme.accentText
                font.pixelSize: Theme.fontSmall + 1
                font.weight: Font.Bold
            }
        }
    }

    Box {
        visible: !root.dragging
        anchors { horizontalCenter: parent.horizontalCenter; top: parent.top; topMargin: 48 }
        width: hint.implicitWidth + 32
        height: 40
        radius: Theme.radiusFull
        color: Theme.background
        border.width: Theme.borderWidth
        border.color: Theme.frame

        Txt {
            id: hint
            anchors.centerIn: parent
            text: "Drag across this screen to pick the region to share"
            font.weight: Font.Medium
        }
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.CrossCursor
        onPressed: mouse => {
            root.start = root.clamped(mouse.x, mouse.y);
            root.end = root.start;
            root.dragging = true;
        }
        onPositionChanged: mouse => root.end = root.clamped(mouse.x, mouse.y)
        onReleased: {
            root.dragging = false;
            if (root.areaWidth < 8 || root.areaHeight < 8)
                return;
            root.drawn({
                output: root.screen.name,
                x: Math.round(root.areaX),
                y: Math.round(root.areaY),
                width: Math.round(root.areaWidth),
                height: Math.round(root.areaHeight)
            });
        }
    }

    Item {
        anchors.fill: parent
        focus: true
        Keys.onEscapePressed: root.abandoned()
    }
}
