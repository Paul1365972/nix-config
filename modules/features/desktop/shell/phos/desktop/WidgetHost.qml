import QtQuick
import qs.theme
import qs.services
import qs.components
import "SnapMath.js" as SnapMath

Item {
    id: host

    required property string widgetId
    required property string widgetLabel
    required property real sceneWidth
    required property real sceneHeight
    property bool editMode: false
    property var peerRects: []
    default property alias widgetBody: contentLayer.data

    readonly property var saved: DesktopLayout.rectFor(Theme.rice.key, widgetId)
    readonly property bool isSelected: editMode && Edit.selectedWidget === widgetId
    readonly property bool isLocked: Boolean(saved.locked)

    property bool dragging: false
    property real dragX: saved.x
    property real dragY: saved.y

    visible: saved.visible && (editMode || Settings.showWidgets)
    x: dragging ? dragX : Math.min(Math.max(12, saved.x), Math.max(12, sceneWidth - width - 12))
    y: dragging ? dragY : Math.min(Math.max(12, saved.y), Math.max(12, sceneHeight - height - 12))
    width: contentLayer.childrenRect.width > 0 ? contentLayer.childrenRect.width : saved.width
    height: contentLayer.childrenRect.height > 0 ? contentLayer.childrenRect.height : saved.height
    z: dragging ? 20 : (isSelected ? 10 : 1)

    Item {
        id: contentLayer
        anchors.fill: parent
        enabled: !host.editMode
    }

    Rectangle {
        visible: host.editMode
        anchors.fill: parent
        anchors.margins: -4
        radius: Math.max(6, Theme.radius + 4)
        color: host.isSelected ? Qt.alpha(Theme.accent, 0.14) : "transparent"
        border.width: host.isSelected ? 2.5 : 1.5
        border.color: host.isLocked ? Theme.warning : (host.isSelected ? Theme.accent : Qt.alpha(Theme.frame, 0.55))

        MouseArea {
            anchors.fill: parent
            cursorShape: host.isLocked ? Qt.ForbiddenCursor : (host.dragging ? Qt.ClosedHandCursor : Qt.OpenHandCursor)

            property real startLocalX: 0
            property real startLocalY: 0
            property real originX: 0
            property real originY: 0

            onPressed: mouse => {
                Edit.selectedWidget = host.widgetId;
                if (host.isLocked)
                    return;
                const mapped = mapToItem(host.parent, mouse.x, mouse.y);
                startLocalX = mapped.x;
                startLocalY = mapped.y;
                originX = host.x;
                originY = host.y;
                host.dragX = originX;
                host.dragY = originY;
                host.dragging = true;
                Edit.dragging = true;
            }

            onPositionChanged: mouse => {
                if (!host.dragging)
                    return;
                const mapped = mapToItem(host.parent, mouse.x, mouse.y);
                const rawX = originX + (mapped.x - startLocalX);
                const rawY = originY + (mapped.y - startLocalY);
                const snapped = SnapMath.snap(
                    { x: rawX, y: rawY, width: host.width, height: host.height },
                    host.peerRects,
                    host.sceneWidth,
                    host.sceneHeight
                );
                host.dragX = snapped.x;
                host.dragY = snapped.y;
                Edit.guides = snapped.guides;
            }

            onReleased: {
                if (!host.dragging)
                    return;
                host.dragging = false;
                Edit.clearGuides();
                DesktopLayout.setWidgetPos(Theme.rice.key, host.widgetId, host.dragX, host.dragY);
            }
        }

        Row {
            anchors { right: parent.right; top: parent.top; rightMargin: 6; topMargin: -14 }
            spacing: 4

            Rectangle {
                width: tagText.implicitWidth + 12
                height: 20
                radius: 999
                color: Theme.barSurface
                border.width: 1
                border.color: Theme.frame

                Txt {
                    id: tagText
                    anchors.centerIn: parent
                    text: host.widgetLabel
                    font.pixelSize: 10
                    font.weight: Font.Bold
                    color: Theme.barText
                }
            }

            Clickable {
                width: 22
                height: 20
                radius: 999
                restColor: host.isLocked ? Theme.warning : Theme.barSurface
                showBorder: true
                onClicked: DesktopLayout.setWidgetLocked(Theme.rice.key, host.widgetId, !host.isLocked)

                Icon {
                    anchors.centerIn: parent
                    name: host.isLocked ? "lock" : "lock_open"
                    size: 12
                    color: host.isLocked ? "#191919" : Theme.barText
                }
            }

            Clickable {
                width: 22
                height: 20
                radius: 999
                restColor: Theme.barSurface
                showBorder: true
                onClicked: DesktopLayout.setWidgetVisible(Theme.rice.key, host.widgetId, false)

                Icon {
                    anchors.centerIn: parent
                    name: "close"
                    size: 12
                    color: Theme.barText
                }
            }
        }
    }
}
