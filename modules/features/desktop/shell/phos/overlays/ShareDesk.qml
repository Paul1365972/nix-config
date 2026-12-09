pragma ComponentBehavior: Bound

import QtQuick
import Quickshell.Hyprland
import Quickshell.Wayland
import qs.theme
import qs.services
import qs.components

Item {
    id: root

    required property var output
    required property var windows

    readonly property HyprlandMonitor monitor: Hyprland.monitors.values.find(candidate => candidate.name === output.name) ?? null
    readonly property var shown: windows.filter(window => window.workspaceId === root.monitor?.activeWorkspace?.id)
    readonly property real zoom: width / output.width

    clip: true

    Rectangle {
        anchors.fill: parent
        color: Theme.background
    }

    Image {
        anchors.fill: parent
        visible: Wallpapers.usingImage
        source: Wallpapers.source
        sourceSize: Qt.size(640, 400)
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
    }

    Repeater {
        model: root.shown

        Item {
            id: placed

            required property var modelData

            x: (modelData.x - root.output.x) * root.zoom
            y: (modelData.y - root.output.y) * root.zoom
            width: modelData.width * root.zoom
            height: modelData.height * root.zoom

            ScreencopyView {
                id: preview
                anchors.fill: parent
                captureSource: placed.modelData.source
                live: true
                visible: hasContent
            }

            Rectangle {
                anchors.fill: parent
                visible: !preview.hasContent
                radius: 3
                color: Theme.surfaceHigh

                AppIcon {
                    anchors.centerIn: parent
                    size: Math.max(10, Math.min(32, parent.width / 3, parent.height / 3))
                    application: placed.modelData.application
                }
            }
        }
    }
}
