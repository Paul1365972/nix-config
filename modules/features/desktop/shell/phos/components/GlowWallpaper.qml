pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Shapes
import qs.theme

Item {
    id: root

    property var scheme: Theme.scheme

    Box {
        anchors.fill: parent
        radius: 0
        color: root.scheme.dark ? Qt.darker(Qt.color(root.scheme.background), 1.25) : root.scheme.background
    }

    Repeater {
        model: [
            { x: 0.16, y: 0.20, reach: 0.62, dark: 0.50, light: 0.70 },
            { x: 0.90, y: 0.88, reach: 0.58, dark: 0.42, light: 0.65 },
            { x: 0.74, y: 0.14, reach: 0.34, dark: 0.30, light: 0.55 }
        ]

        Shape {
            id: glow

            required property var modelData
            required property int index
            readonly property real strength: root.scheme.dark ? modelData.dark : modelData.light
            property color tint: root.scheme.glows[index]

            anchors.fill: parent

            Behavior on tint {
                ColorAnimation { duration: Theme.durationColor * 2; easing.type: Easing.InOutCubic }
            }

            ShapePath {
                strokeColor: "transparent"
                fillGradient: RadialGradient {
                    centerX: glow.width * glow.modelData.x
                    centerY: glow.height * glow.modelData.y
                    centerRadius: Math.max(glow.width, glow.height) * glow.modelData.reach
                    focalX: centerX
                    focalY: centerY

                    GradientStop { position: 0; color: Qt.alpha(glow.tint, glow.strength) }
                    GradientStop { position: 0.45; color: Qt.alpha(glow.tint, glow.strength * 0.38) }
                    GradientStop { position: 1; color: Qt.alpha(glow.tint, 0) }
                }
                PathRectangle { width: glow.width; height: glow.height }
            }
        }
    }
}
