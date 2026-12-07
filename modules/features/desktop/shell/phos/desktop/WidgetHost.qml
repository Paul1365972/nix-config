import QtQuick
import qs.theme
import qs.services
import qs.components
import "SnapMath.js" as SnapMath

Item {
    id: host

    required property var modelData
    required property real sceneWidth
    required property real sceneHeight
    property bool editMode: false
    property var peerRects: []

    readonly property string widgetId: modelData.id
    readonly property var placement: Look.widgets[widgetId]
    readonly property bool isSelected: editMode && Edit.selectedWidget === widgetId
    readonly property bool isLocked: placement.locked
    readonly property bool configurable: modelData.faces !== undefined || modelData.options !== undefined
    readonly property string settingsJson: JSON.stringify(Look.widgetSettings(widgetId))
    readonly property var settings: JSON.parse(settingsJson)
    readonly property string face: settings.face
    readonly property var options: settings.options

    readonly property real barClearance: Theme.barInset + Theme.barHeight + 8
    readonly property real topInset: Theme.barBottom ? 12 : barClearance
    readonly property real bottomInset: Theme.barBottom ? barClearance : 12

    property bool dragging: false
    property real dragX: placement.x
    property real dragY: placement.y

    visible: placement.visible && (editMode || Settings.showWidgets)
    x: dragging ? dragX : Math.min(Math.max(12, placement.x), Math.max(12, sceneWidth - width - 12))
    y: dragging ? dragY : Math.min(Math.max(topInset, placement.y), Math.max(topInset, sceneHeight - height - bottomInset))
    width: body.item ? body.implicitWidth : placement.width
    height: body.item ? body.implicitHeight : placement.height
    z: dragging ? 20 : (isSelected ? 10 : 1)

    Loader {
        id: body
        active: host.placement.visible
        enabled: !host.editMode
        Component.onCompleted: setSource(Qt.resolvedUrl(`widgets/${host.modelData.component}.qml`), host.configurable ? { host: host } : {})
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
                Edit.selectWidget(host.widgetId);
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
                const snapped = SnapMath.snap(
                    { x: originX + (mapped.x - startLocalX), y: originY + (mapped.y - startLocalY), width: host.width, height: host.height },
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
                Look.setWidgetPosition(host.widgetId, host.dragX, host.dragY);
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
                    text: host.modelData.label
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
                onClicked: Look.setWidgetLocked(host.widgetId, !host.isLocked)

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
                onClicked: Look.setWidgetVisible(host.widgetId, false)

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
