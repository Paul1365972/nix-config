pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Shapes
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import qs.theme

Scope {
    id: root

    required property ShellScreen modelData

    readonly property ShellScreen screen: modelData
    readonly property bool fullscreen: Hyprland.monitorFor(screen)?.activeWorkspace?.hasFullscreen ?? false

    Variants {
        model: [
            { top: true, left: true },
            { top: true, left: false },
            { top: false, left: true },
            { top: false, left: false }
        ]

        PanelWindow {
            id: corner

            required property var modelData
            readonly property int size: Theme.radius

            screen: root.screen
            visible: !root.fullscreen
            anchors {
                top: corner.modelData.top
                bottom: !corner.modelData.top
                left: corner.modelData.left
                right: !corner.modelData.left
            }
            implicitWidth: size
            implicitHeight: size
            exclusionMode: ExclusionMode.Normal
            exclusiveZone: 0
            color: "transparent"
            mask: Region {}
            WlrLayershell.layer: WlrLayer.Top
            WlrLayershell.namespace: "phos-corner"

            Shape {
                anchors.fill: parent
                preferredRendererType: Shape.CurveRenderer
                transform: Scale {
                    origin.x: corner.size / 2
                    origin.y: corner.size / 2
                    xScale: corner.modelData.left ? 1 : -1
                    yScale: corner.modelData.top ? 1 : -1
                }

                ShapePath {
                    fillColor: corner.modelData.top ? Theme.panel : "#000000"
                    strokeColor: "transparent"
                    startX: 0
                    startY: 0
                    PathLine {
                        x: corner.size
                        y: 0
                    }
                    PathArc {
                        x: 0
                        y: corner.size
                        radiusX: corner.size
                        radiusY: corner.size
                        direction: PathArc.Counterclockwise
                    }
                    PathLine {
                        x: 0
                        y: 0
                    }
                }
            }
        }
    }
}
