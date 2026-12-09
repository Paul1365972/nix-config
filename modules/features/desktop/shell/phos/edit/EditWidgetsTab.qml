pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import qs.theme
import qs.services
import qs.components
import "../desktop/SnapMath.js" as SnapMath
import "../desktop/Widgets.js" as Widgets

ColumnLayout {
    id: root

    readonly property var selected: Widgets.find(Edit.selectedWidget) ?? null

    spacing: 8

    EditInspector {
        Layout.fillWidth: true
        Layout.preferredHeight: 32
        entry: root.selected
        settings: Look.widgetSettings(Edit.selectedWidget)
        placeholder: "Click a widget below or on the stage to change its face and options"
        onFaceChosen: key => Look.setWidgetFace(Edit.selectedWidget, key)
        onOptionChosen: (key, value) => Look.setWidgetOption(Edit.selectedWidget, key, value)
        onDismissed: Edit.selectedWidget = ""
    }

    ListView {
        id: list
        Layout.fillWidth: true
        Layout.fillHeight: true
        orientation: ListView.Horizontal
        spacing: 10
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        model: Widgets.list

        WheelHandler {
            onWheel: event => {
                const delta = event.angleDelta.y !== 0 ? event.angleDelta.y : event.angleDelta.x;
                list.contentX = Math.max(0, Math.min(Math.max(0, list.contentWidth - list.width), list.contentX - delta));
            }
        }

        delegate: Clickable {
            id: tile

            required property var modelData
            readonly property var placement: Look.widgets[modelData.id]
            readonly property bool shown: placement.visible
            readonly property bool locked: placement.locked
            readonly property bool selected: Edit.selectedWidget === modelData.id

            width: 178
            height: list.height
            radius: Theme.radius
            restColor: Theme.surfaceHigh
            showBorder: Theme.borderWidth > 1
            onClicked: {
                if (!shown)
                    Look.setWidgetVisible(modelData.id, true);
                Edit.selectedWidget = modelData.id;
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
                x: 10
                y: 10
                width: 36
                height: 36
                radius: Theme.radiusSmall
                color: tile.shown ? Theme.accent : Qt.alpha(Theme.text, 0.08)

                Icon {
                    anchors.centerIn: parent
                    name: tile.modelData.icon
                    size: 20
                    filled: tile.shown
                    color: tile.shown ? Theme.accentText : Theme.textMuted
                }
            }

            Clickable {
                id: visibility
                anchors { right: parent.right; top: parent.top; margins: 10 }
                width: 24
                height: 24
                radius: Math.min(12, Theme.radiusSmall)
                restColor: tile.shown ? Theme.accent : "transparent"
                onClicked: {
                    Look.setWidgetVisible(tile.modelData.id, !tile.shown);
                    if (tile.selected)
                        Edit.selectedWidget = "";
                }

                Rectangle {
                    anchors.fill: parent
                    visible: !tile.shown
                    radius: visibility.effectiveRadius
                    color: "transparent"
                    border.width: 1.5
                    border.color: Theme.textFaint
                }

                Icon {
                    anchors.centerIn: parent
                    visible: tile.shown
                    name: "check"
                    size: 16
                    color: Theme.accentText
                }
            }

            Column {
                anchors { left: parent.left; bottom: parent.bottom; margins: 10 }
                width: parent.width - 52
                spacing: 1

                Txt {
                    width: parent.width
                    text: tile.modelData.label
                    color: tile.shown ? Theme.text : Theme.textMuted
                    font.weight: Font.Bold
                }

                Txt {
                    width: parent.width
                    text: tile.shown ? SnapMath.anchorName(tile.placement.anchor) : "Hidden"
                    color: Theme.textFaint
                    font.pixelSize: Theme.fontSmall - 1
                }
            }

            IconButton {
                visible: tile.shown
                anchors { right: parent.right; bottom: parent.bottom; margins: 7 }
                width: 28
                height: 28
                icon: tile.locked ? "lock" : "lock_open"
                iconSize: 16
                filled: tile.locked
                restColor: tile.locked ? Theme.warning : "transparent"
                iconColor: tile.locked ? "#191919" : Theme.textFaint
                onClicked: Look.setWidgetLocked(tile.modelData.id, !tile.locked)
            }
        }
    }
}
