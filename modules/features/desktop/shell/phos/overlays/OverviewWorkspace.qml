pragma ComponentBehavior: Bound

import QtQuick
import Quickshell.Widgets
import qs.theme
import qs.services
import qs.components

Item {
    id: root

    required property var workspace
    property bool selected: false
    property int markedWindow: -1
    property var matches: null
    readonly property bool empty: workspace.windows.length === 0
    property string liftedAddress: ""

    readonly property var departed: ({ address: "", title: "", application: "", x: 0, y: 0, width: 0, height: 0, active: false, source: null })
    readonly property real zoom: Math.min(width / workspace.frame.width, height / workspace.frame.height)
    readonly property bool receiving: drop.containsDrag
    readonly property bool emphasised: selected || receiving || area.containsMouse

    signal activated
    signal windowActivated(var window)
    signal windowLifted(var window, point position)
    signal windowCarried(point position)
    signal windowReleased
    signal windowCancelled
    signal received

    ClippingRectangle {
        id: face
        anchors.centerIn: parent
        width: root.workspace.frame.width * root.zoom
        height: root.workspace.frame.height * root.zoom
        radius: Theme.radius
        color: Theme.surface

        Image {
            anchors.fill: parent
            visible: !root.empty && Wallpapers.usingImage
            source: visible ? Wallpapers.source : ""
            sourceSize: Qt.size(480, 300)
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            opacity: 0.6
        }

        MouseArea {
            id: area
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.activated()
        }

        Txt {
            anchors.centerIn: parent
            visible: root.empty && !root.workspace.special
            text: root.workspace.label
            font.pixelSize: Math.min(42, face.height * 0.35)
            font.weight: Font.DemiBold
            color: root.emphasised || root.workspace.focused ? Theme.accentInk : Theme.textFaint
        }

        Icon {
            anchors.centerIn: parent
            visible: root.empty && root.workspace.special && face.height > 96
            name: root.workspace.icon
            size: 28
            color: root.emphasised ? Theme.accentInk : Theme.textFaint
        }

        Repeater {
            model: root.workspace.windows.length

            OverviewWindow {
                required property int index

                window: root.workspace.windows[index] ?? root.departed
                matches: !root.matches || root.matches.includes(window)
                frame: root.workspace.frame
                zoom: root.zoom
                marked: root.selected && root.markedWindow === index
                lifted: root.liftedAddress === window.address
                onActivated: root.windowActivated(window)
                onLift: position => root.windowLifted(window, position)
                onCarried: position => root.windowCarried(position)
                onReleased: root.windowReleased()
                onCancelled: root.windowCancelled()
            }
        }
    }

    Rectangle {
        anchors.fill: face
        radius: face.radius
        color: root.receiving ? Qt.alpha(Theme.accent, 0.18) : "transparent"
        border.width: root.emphasised ? 3 : Math.max(1, Theme.borderWidth)
        border.color: root.emphasised ? Theme.accentInk : Theme.borderWidth > 1 ? Theme.frame : Theme.outline
    }

    Box {
        visible: !root.empty || root.workspace.special
        x: face.x + 8
        y: face.y + 8
        width: badge.implicitWidth + 16
        height: 22
        radius: Theme.radiusFull
        color: root.workspace.focused ? Theme.accent : Qt.alpha(Theme.background, 0.88)
        border.width: Theme.borderWidth > 1 ? 1.5 : 0
        border.color: Theme.frame

        Row {
            id: badge
            anchors.centerIn: parent
            spacing: 4

            Icon {
                visible: root.workspace.icon !== "" && (!root.empty || face.height <= 96)
                anchors.verticalCenter: parent.verticalCenter
                name: root.workspace.icon
                size: 14
                color: label.color
            }

            Txt {
                id: label
                anchors.verticalCenter: parent.verticalCenter
                text: root.workspace.label
                elide: Text.ElideRight
                width: Math.min(implicitWidth, Math.max(0, face.width - (root.workspace.special ? 50 : 32)))
                color: root.workspace.focused ? Theme.accentText : Theme.text
                font.pixelSize: Theme.fontSmall
                font.weight: Font.Bold
            }
        }
    }

    DropArea {
        id: drop
        anchors.fill: face
        keys: ["phos-window"]
        onDropped: root.received()
    }
}
