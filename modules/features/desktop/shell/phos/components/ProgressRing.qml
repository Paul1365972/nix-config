import QtQuick
import QtQuick.Shapes
import qs.theme

Shape {
    id: root

    property real fraction: 0
    property color tint: Theme.accentInk
    property color track: Qt.alpha(tint, 0.24)
    property real thickness: 2.5

    readonly property real reach: (Math.min(width, height) - thickness) / 2

    implicitWidth: 20
    implicitHeight: 20
    preferredRendererType: Shape.CurveRenderer

    ShapePath {
        strokeColor: root.track
        strokeWidth: root.thickness
        fillColor: "transparent"

        PathAngleArc {
            centerX: root.width / 2
            centerY: root.height / 2
            radiusX: root.reach
            radiusY: root.reach
            sweepAngle: 360
        }
    }

    ShapePath {
        strokeColor: root.fraction > 0 ? root.tint : "transparent"
        strokeWidth: root.thickness
        fillColor: "transparent"
        capStyle: ShapePath.RoundCap

        PathAngleArc {
            centerX: root.width / 2
            centerY: root.height / 2
            radiusX: root.reach
            radiusY: root.reach
            startAngle: -90
            sweepAngle: 360 * Math.max(0, Math.min(1, root.fraction))
        }
    }
}
