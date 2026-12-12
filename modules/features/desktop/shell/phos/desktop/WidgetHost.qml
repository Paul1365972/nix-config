import QtQuick
import qs.theme
import qs.services
import qs.components
import "SnapMath.js" as SnapMath

Item {
    id: host

    required property var modelData
    required property DesktopScene scene

    readonly property bool exposed: visible && !editMode && !Look.editing && !Occlusion.covered(scene.screen, Qt.rect(x, y, width, height))
    readonly property bool editMode: scene.editMode
    readonly property real sceneWidth: scene.width
    readonly property real sceneHeight: scene.height
    readonly property var desk: scene.desk
    readonly property string widgetId: modelData.id
    readonly property var placement: Look.widgets[widgetId]
    readonly property var home: SnapMath.resolved(placement, desk, { width: width, height: height })
    readonly property bool isSelected: editMode && Edit.selectedWidget === widgetId
    readonly property bool isLocked: placement.locked
    readonly property bool configurable: modelData.faces !== undefined || modelData.options !== undefined
    readonly property string settingsJson: JSON.stringify(Look.widgetSettings(widgetId))
    readonly property var settings: JSON.parse(settingsJson)
    readonly property string face: settings.face
    readonly property var options: settings.options

    property bool dragging: false
    property real dragX: 0
    property real dragY: 0
    property var peerRects: []

    visible: placement.visible && (editMode || Settings.showWidgets)
    x: dragging ? dragX : home.x
    y: dragging ? dragY : home.y
    width: body.item ? body.implicitWidth : modelData.width
    height: body.item ? body.implicitHeight : modelData.height
    z: dragging ? 20 : (isSelected ? 10 : 1)

    Loader {
        id: body
        active: host.visible
        enabled: !host.editMode
        Component.onCompleted: setSource(Qt.resolvedUrl(`widgets/${host.modelData.component}.qml`), { host: host })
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
                host.peerRects = host.scene.peersFor(host.widgetId);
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
                    host.desk
                );
                host.dragX = snapped.x;
                host.dragY = snapped.y;
                Edit.guides = snapped.guides;
            }

            onReleased: {
                if (!host.dragging)
                    return;
                Look.setWidgetPlacement(host.widgetId, SnapMath.anchored(Qt.rect(host.dragX, host.dragY, host.width, host.height), host.desk));
                host.dragging = false;
                Edit.clearGuides();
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
