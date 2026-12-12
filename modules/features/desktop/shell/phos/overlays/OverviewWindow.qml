import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets
import qs.theme
import qs.components

Item {
    id: root

    required property var window
    required property var frame
    required property real zoom
    property bool matches: true
    property bool marked: false
    property bool lifted: false

    readonly property bool hovered: grip.containsMouse
    readonly property int dragThreshold: 8

    signal activated
    signal lift(point position)
    signal carried(point position)
    signal released
    signal cancelled

    x: (window.x - frame.x) * zoom
    y: (window.y - frame.y) * zoom
    width: Math.max(12, window.width * zoom)
    height: Math.max(12, window.height * zoom)
    z: hovered || marked ? 1 : 0
    opacity: lifted || (!matches && !hovered) ? 0.35 : 1

    ClippingRectangle {
        id: tile
        anchors.fill: parent
        radius: Math.min(Theme.radiusSmall, 8)
        color: Theme.surfaceHigh
        border.width: root.hovered || root.marked ? 2 : 1
        border.color: root.hovered || root.marked || root.window.active ? Theme.accentInk : Theme.outline

        ScreencopyView {
            id: preview
            anchors.fill: parent
            anchors.margins: tile.border.width
            captureSource: root.window.source
            live: !hasContent || root.hovered || root.marked
            visible: hasContent
        }

        AppIcon {
            anchors.centerIn: parent
            visible: !preview.hasContent
            size: Math.max(12, Math.min(40, parent.width - 10, parent.height - 10))
            application: root.window.application ?? ""
        }

        Rectangle {
            visible: (root.hovered || root.marked || !preview.hasContent) && parent.height > 72 && parent.width > 68
            anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
            height: 20
            color: Qt.alpha(Theme.background, 0.86)

            Txt {
                anchors { fill: parent; leftMargin: 6; rightMargin: 6 }
                text: root.window.title
                font.pixelSize: 11
                font.weight: Font.DemiBold
            }
        }
    }

    MouseArea {
        id: grip

        property point origin
        property bool carrying: false

        anchors.fill: parent
        hoverEnabled: true
        preventStealing: true
        cursorShape: carrying ? Qt.ClosedHandCursor : Qt.PointingHandCursor
        onPressed: mouse => origin = Qt.point(mouse.x, mouse.y)
        onPositionChanged: mouse => {
            if (!pressed)
                return;
            const position = mapToItem(null, mouse.x, mouse.y);
            if (carrying) {
                root.carried(position);
            } else if (Math.hypot(mouse.x - origin.x, mouse.y - origin.y) > root.dragThreshold) {
                carrying = true;
                root.lift(position);
            }
        }
        onReleased: {
            if (carrying)
                root.released();
            else
                root.activated();
            carrying = false;
        }
        onCanceled: {
            if (carrying)
                root.cancelled();
            carrying = false;
        }
    }
}
