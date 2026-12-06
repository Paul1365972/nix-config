pragma ComponentBehavior: Bound

import QtQuick
import qs.theme
import qs.services
import qs.components

ListView {
    id: root

    readonly property string riceKey: Theme.rice.key

    orientation: ListView.Horizontal
    spacing: 10
    clip: true
    boundsBehavior: Flickable.StopAtBounds
    model: DesktopLayout.widgetCatalog

    WheelHandler {
        onWheel: event => {
            const delta = event.angleDelta.y !== 0 ? event.angleDelta.y : event.angleDelta.x;
            root.contentX = Math.max(0, Math.min(Math.max(0, root.contentWidth - root.width), root.contentX - delta));
        }
    }

    delegate: Clickable {
        id: tile

        required property var modelData
        readonly property var placement: DesktopLayout.rectFor(root.riceKey, modelData.id)
        readonly property bool shown: Boolean(placement.visible)
        readonly property bool locked: Boolean(placement.locked)
        readonly property bool selected: shown && Edit.selectedWidget === modelData.id

        width: 178
        height: root.height
        radius: Theme.radius
        restColor: Theme.surfaceHigh
        showBorder: Theme.borderWidth > 1
        onClicked: {
            const next = !shown;
            DesktopLayout.setWidgetVisible(root.riceKey, modelData.id, next);
            Edit.selectedWidget = next ? modelData.id : "";
        }

        Rectangle {
            visible: tile.selected
            anchors.fill: parent
            radius: tile.radius
            color: "transparent"
            border.width: 2
            border.color: Theme.accentInk
        }

        Rectangle {
            x: 12
            y: 12
            width: 40
            height: 40
            radius: Theme.radiusSmall
            color: tile.shown ? Theme.accent : Qt.alpha(Theme.text, 0.08)

            Icon {
                anchors.centerIn: parent
                name: tile.modelData.icon
                size: 22
                filled: tile.shown
                color: tile.shown ? Theme.accentText : Theme.textMuted
            }
        }

        Rectangle {
            anchors { right: parent.right; top: parent.top; margins: 12 }
            width: 22
            height: 22
            radius: Math.min(11, Theme.radiusSmall)
            color: tile.shown ? Theme.accent : "transparent"
            border.width: tile.shown ? 0 : 1.5
            border.color: Theme.textFaint

            Icon {
                anchors.centerIn: parent
                visible: tile.shown
                name: "check"
                size: 16
                color: Theme.accentText
            }
        }

        Column {
            anchors { left: parent.left; bottom: parent.bottom; margins: 12 }
            width: parent.width - 56
            spacing: 1

            Txt {
                width: parent.width
                text: tile.modelData.label
                color: tile.shown ? Theme.text : Theme.textMuted
                font.weight: Font.Bold
            }

            Txt {
                width: parent.width
                text: tile.shown ? `${tile.modelData.width} × ${tile.modelData.height}` : "Hidden"
                color: Theme.textFaint
                font.pixelSize: Theme.fontSmall - 1
            }
        }

        IconButton {
            visible: tile.shown
            anchors { right: parent.right; bottom: parent.bottom; margins: 9 }
            width: 28
            height: 28
            icon: tile.locked ? "lock" : "lock_open"
            iconSize: 16
            filled: tile.locked
            restColor: tile.locked ? Theme.warning : "transparent"
            iconColor: tile.locked ? "#191919" : Theme.textFaint
            onClicked: DesktopLayout.setWidgetLocked(root.riceKey, tile.modelData.id, !tile.locked)
        }
    }
}
