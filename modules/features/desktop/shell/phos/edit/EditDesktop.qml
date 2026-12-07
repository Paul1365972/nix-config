pragma ComponentBehavior: Bound

import QtQuick
import Quickshell.Widgets
import qs.theme
import qs.services
import qs.components
import qs.desktop
import qs.bar
import qs.dock

Overlay {
    id: root

    property real reveal: 0

    readonly property real topGap: 20
    readonly property real cardScale: area.height > 0
        ? Math.max(0.4, Math.min(0.76, (area.height - topGap - shelf.height - 36) / area.height))
        : 0.76
    readonly property real liveScale: 1 - (1 - cardScale) * reveal

    name: "edit"
    color: Qt.darker(Theme.background, Theme.light ? 1.1 : 1.5)

    Component.onCompleted: revealAnimation.start()
    Component.onDestruction: {
        Edit.clearSelection();
        Edit.clearGuides();
    }

    Shortcut {
        sequences: ["Ctrl+Z"]
        onActivated: Look.undo()
    }

    Shortcut {
        sequences: ["Ctrl+Shift+Z", "Ctrl+Y"]
        onActivated: Look.redo()
    }

    NumberAnimation {
        id: revealAnimation
        target: root
        property: "reveal"
        from: 0
        to: 1
        duration: Shell.powerSaving ? 0 : 340
        easing.type: Easing.OutCubic
    }

    Item {
        id: area
        anchors.fill: parent

        MouseArea {
            anchors.fill: parent
            onClicked: Edit.clearSelection()
        }

        Canvas {
            id: dots

            readonly property color dotColor: Qt.alpha(Theme.text, Theme.light ? 0.22 : 0.16)

            anchors.fill: parent
            onDotColorChanged: requestPaint()
            onPaint: {
                const context = getContext("2d");
                context.clearRect(0, 0, width, height);
                context.fillStyle = dotColor;
                for (let row = 14; row < height; row += 28) {
                    for (let column = 14; column < width; column += 28)
                        context.fillRect(column - 1, row - 1, 2, 2);
                }
            }
        }

        Stamp {
            x: 28
            y: 30
            text: "Edit mode"
            opacity: root.reveal
        }

        Item {
            id: frame
            width: area.width
            height: area.height
            y: root.topGap * root.reveal
            scale: root.liveScale
            transformOrigin: Item.Top

            Rectangle {
                visible: Theme.hardShadow > 0
                x: Theme.look.key === "sekaipop" ? 0 : Theme.hardShadow * 3
                y: Theme.hardShadow * 3
                width: parent.width
                height: parent.height
                radius: card.radius
                color: Theme.shadowColor
                opacity: root.reveal
            }

            ClippingRectangle {
                id: card
                anchors.fill: parent
                radius: (Theme.radiusLarge + 6) * root.reveal
                color: Theme.background

                DesktopScene {
                    anchors.fill: parent
                    screen: root.screen
                    editMode: true
                    animated: false
                }

                BarContent {
                    anchors { left: parent.left; right: parent.right }
                    y: Theme.barBottom ? parent.height - height - Theme.barInset - Theme.barShadow : Theme.barInset
                    height: Theme.barHeight
                    screen: root.screen
                    barWindow: root
                    preview: true
                }

                DockContent {
                    visible: Look.dock
                    anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 8 + Theme.dockLift }
                    screen: root.screen
                    preview: true
                }

                EditGuides {
                    anchors.fill: parent
                    sceneScale: root.cardScale
                }
            }

            Rectangle {
                anchors.fill: parent
                radius: card.radius
                color: "transparent"
                border.width: Math.max(2, Theme.borderWidth + 1)
                border.color: Theme.frame
                opacity: root.reveal
            }
        }

        EditShelf {
            id: shelf
            anchors.horizontalCenter: parent.horizontalCenter
            y: area.height - (height + 18) * root.reveal
            width: Math.min(area.width - 48, 1240)
            sceneWidth: area.width
            sceneHeight: area.height
            opacity: root.reveal
        }
    }
}
