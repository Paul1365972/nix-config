pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Shapes
import qs.theme
import qs.components
import "../services/EqualizerMath.js" as EqualizerMath

Item {
    id: root

    required property var gains
    property bool muted: false

    signal moved(int index, real gain)
    signal settled

    readonly property int sampleCount: 96
    readonly property real plotTop: 14
    readonly property real plotBottom: height - 26
    readonly property real zeroY: (plotTop + plotBottom) / 2
    readonly property real decibelHeight: (plotBottom - plotTop) / (2 * EqualizerMath.range)
    readonly property color ink: muted ? Theme.textFaint : Theme.accentInk
    readonly property int activeBand: pointer.pressed ? pointer.band : pointer.containsMouse ? bandAt(pointer.mouseX) : -1
    readonly property var bandXs: EqualizerMath.bands.map(band => width * EqualizerMath.position(band.frequency))
    readonly property var trace: EqualizerMath.curve(gains, sampleCount).map((decibel, index) => Qt.point(width * index / (sampleCount - 1), gainY(decibel)))
    readonly property var grid: [-6, 0, 6].map(decibel => [Qt.point(0, gainY(decibel)), Qt.point(width, gainY(decibel))])
        .concat(bandXs.map(bandX => [Qt.point(bandX, plotTop), Qt.point(bandX, plotBottom)]))

    function gainY(gain: real): real {
        return zeroY - Math.max(-EqualizerMath.range - 1, Math.min(EqualizerMath.range + 1, gain)) * decibelHeight;
    }

    function bandAt(x: real): int {
        return bandXs.reduce((nearest, bandX, index) => Math.abs(bandX - x) < Math.abs(bandXs[nearest] - x) ? index : nearest, 0);
    }

    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            strokeColor: Qt.alpha(Theme.text, 0.14)
            strokeWidth: 1
            fillColor: "transparent"

            PathMultiline { paths: root.grid }
        }

        ShapePath {
            strokeColor: "transparent"
            fillColor: Qt.alpha(root.ink, 0.16)

            PathPolyline { path: [Qt.point(0, root.zeroY), ...root.trace, Qt.point(root.width, root.zeroY)] }
        }

        ShapePath {
            strokeColor: root.ink
            strokeWidth: 2.5
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            joinStyle: ShapePath.RoundJoin

            PathPolyline { path: root.trace }
        }
    }

    Repeater {
        model: EqualizerMath.bands

        Item {
            id: band

            required property var modelData
            required property int index

            readonly property bool active: index === root.activeBand
            readonly property real gain: root.gains[index]

            x: root.bandXs[index]

            Rectangle {
                x: -width / 2
                y: root.gainY(band.gain) - height / 2
                width: band.active ? 16 : 12
                height: width
                radius: width / 2
                color: band.active ? root.ink : Theme.surface
                border.width: 2
                border.color: root.ink

                Behavior on width { NumberAnimation { duration: Theme.durationFast; easing.type: Easing.OutCubic } }
            }

            Txt {
                x: -width / 2
                y: root.plotBottom + 6
                text: band.active ? `${band.gain > 0 ? "+" : ""}${band.gain.toFixed(1)}` : band.modelData.label
                color: band.active ? Theme.text : Theme.textFaint
                font.pixelSize: Theme.fontSmall - 1
                font.weight: band.active ? Font.Bold : Font.Medium
            }
        }
    }

    MouseArea {
        id: pointer

        property int band: 0

        function gainAt(y: real): real {
            return (root.zeroY - y) / root.decibelHeight;
        }

        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onPressed: mouse => {
            band = root.bandAt(mouse.x);
            root.moved(band, gainAt(mouse.y));
        }
        onPositionChanged: mouse => {
            if (pressed)
                root.moved(band, gainAt(mouse.y));
        }
        onReleased: root.settled()
        onDoubleClicked: mouse => root.moved(root.bandAt(mouse.x), 0)
        onWheel: wheel => {
            const index = root.bandAt(wheel.x);
            root.moved(index, root.gains[index] + (wheel.angleDelta.y > 0 ? EqualizerMath.step : -EqualizerMath.step));
            root.settled();
        }
    }
}
