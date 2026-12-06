pragma ComponentBehavior: Bound

import QtQuick
import Quickshell.Widgets
import qs.theme
import qs.services
import qs.components

PathView {
    id: root

    property var entries: []
    property string selectedPath: ""

    readonly property var currentEntry: entries[currentIndex] ?? null
    readonly property real cardWidth: Math.round(Math.min(480, width * 0.38))
    readonly property real cardHeight: Math.round(cardWidth * 0.625)
    readonly property real sag: Math.round(cardHeight * 0.26)
    readonly property real crest: 18 + cardHeight / 2

    signal chosen(string path)

    function focusPath(path: string): void {
        const index = entries.findIndex(entry => entry.path === path);
        if (index >= 0)
            currentIndex = index;
    }

    implicitHeight: cardHeight + sag + 36
    model: entries
    pathItemCount: 5
    cacheItemCount: 2
    preferredHighlightBegin: 0.5
    preferredHighlightEnd: 0.5
    highlightRangeMode: PathView.StrictlyEnforceRange
    snapMode: PathView.SnapToItem
    highlightMoveDuration: Shell.powerSaving ? 0 : 260
    clip: true

    path: Path {
        startX: 0
        startY: root.crest + root.sag

        PathAttribute { name: "itemScale"; value: 0.4 }
        PathAttribute { name: "itemTilt"; value: -18 }
        PathAttribute { name: "itemDepth"; value: 0 }
        PathAttribute { name: "itemFade"; value: 0.5 }

        PathQuad {
            x: root.width / 2
            y: root.crest
            controlX: root.width / 4
            controlY: root.crest
        }

        PathAttribute { name: "itemScale"; value: 1 }
        PathAttribute { name: "itemTilt"; value: 0 }
        PathAttribute { name: "itemDepth"; value: 100 }
        PathAttribute { name: "itemFade"; value: 1 }

        PathQuad {
            x: root.width
            y: root.crest + root.sag
            controlX: root.width * 0.75
            controlY: root.crest
        }

        PathAttribute { name: "itemScale"; value: 0.4 }
        PathAttribute { name: "itemTilt"; value: 18 }
        PathAttribute { name: "itemDepth"; value: 0 }
        PathAttribute { name: "itemFade"; value: 0.5 }
    }

    WheelHandler {
        acceptedDevices: PointerDevice.Mouse
        onWheel: event => {
            const delta = event.angleDelta.y !== 0 ? event.angleDelta.y : -event.angleDelta.x;
            if (delta < 0)
                root.incrementCurrentIndex();
            else if (delta > 0)
                root.decrementCurrentIndex();
        }
    }

    delegate: Item {
        id: slot

        required property var modelData
        required property int index
        readonly property bool centered: PathView.isCurrentItem
        readonly property bool applied: modelData.path === root.selectedPath
        readonly property real cornerRadius: Math.min(18, Theme.radiusLarge)

        width: root.cardWidth
        height: root.cardHeight
        scale: PathView.itemScale ?? 1
        rotation: PathView.itemTilt ?? 0
        z: PathView.itemDepth ?? 0
        opacity: PathView.itemFade ?? 1

        Rectangle {
            visible: Theme.hardShadow > 0
            x: Theme.rice.key === "sekaipop" ? 0 : Theme.hardShadow + 1
            y: Theme.hardShadow + 1
            width: parent.width
            height: parent.height
            radius: slot.cornerRadius
            color: Theme.shadowColor
        }

        ClippingRectangle {
            anchors.fill: parent
            radius: slot.cornerRadius
            color: Theme.surfaceHigh
            border.width: Math.max(slot.centered ? 2 : 1, Theme.borderWidth)
            border.color: Theme.frame

            Icon {
                anchors.centerIn: parent
                visible: thumbnail.status !== Image.Ready
                name: thumbnail.status === Image.Error ? "broken_image" : "image"
                size: 34
                color: Theme.textFaint
            }

            Image {
                id: thumbnail
                anchors.fill: parent
                source: `file://${slot.modelData.path}`
                sourceSize: Qt.size(480, 300)
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
                opacity: status === Image.Ready ? 1 : 0

                Behavior on opacity { NumberAnimation { duration: Theme.duration; easing.type: Easing.OutCubic } }
            }
        }

        Rectangle {
            visible: slot.applied
            anchors { fill: parent; margins: -7 }
            radius: slot.cornerRadius + 7
            color: "transparent"
            border.width: 3
            border.color: Theme.accent
        }

        Rectangle {
            visible: slot.applied
            anchors { right: parent.right; top: parent.top; rightMargin: -14; topMargin: -14 }
            width: 30
            height: 30
            radius: 15
            color: Theme.accent
            border.width: Math.max(1, Theme.borderWidth)
            border.color: Theme.frame

            Icon {
                anchors.centerIn: parent
                name: "check"
                size: 19
                color: Theme.accentText
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                if (slot.centered)
                    root.chosen(slot.modelData.path);
                else
                    root.currentIndex = slot.index;
            }
        }
    }
}
