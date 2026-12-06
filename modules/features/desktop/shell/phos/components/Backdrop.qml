pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Shapes
import qs.theme

Item {
    id: root

    property var look: Theme.look
    property bool animated: false
    property bool pictured: false
    property bool allowOverlayEffects: true
    readonly property var colors: look.backdropColors

    function scatter(index: int, salt: int): real {
        const value = Math.sin(index * 127.1 + salt * 311.7) * 43758.5453;
        return value - Math.floor(value);
    }

    clip: true

    Loader {
        anchors.fill: parent
        sourceComponent: ({
            glow: glow,
            cream: cream,
            sekaipop: sekaipop,
            petals: petals,
            reticle: reticle
        })[root.look.backdrop] ?? glow
    }

    component Halo: Shape {
        id: halo

        property real centerX
        property real centerY
        property real reach
        property color tint

        anchors.fill: parent

        ShapePath {
            strokeColor: "transparent"
            fillGradient: RadialGradient {
                centerX: halo.width * halo.centerX
                centerY: halo.height * halo.centerY
                centerRadius: Math.max(halo.width, halo.height) * halo.reach
                focalX: centerX
                focalY: centerY

                GradientStop { position: 0; color: halo.tint }
                GradientStop { position: 0.45; color: Qt.alpha(halo.tint, halo.tint.a * 0.38) }
                GradientStop { position: 1; color: Qt.alpha(halo.tint, 0) }
            }
            PathRectangle { width: halo.width; height: halo.height }
        }
    }

    Component {
        id: glow

        Rectangle {
            visible: !root.pictured
            color: Qt.darker(Qt.color(root.look.background), 1.2)

            Halo { centerX: 0.16; centerY: 0.20; reach: 0.62; tint: Qt.alpha(root.colors[0], 0.46) }
            Halo { centerX: 0.88; centerY: 0.84; reach: 0.58; tint: Qt.alpha(root.colors[1], 0.38) }
            Halo { centerX: 0.72; centerY: 0.16; reach: 0.36; tint: Qt.alpha(root.colors[2], 0.30) }
        }
    }

    Component {
        id: cream

        Rectangle {
            visible: !root.pictured
            color: root.colors[2]

            Halo { centerX: 0.18; centerY: 0.24; reach: 0.65; tint: Qt.alpha(root.colors[0], 0.72) }
            Halo { centerX: 0.82; centerY: 0.76; reach: 0.65; tint: Qt.alpha(root.colors[1], 0.72) }
        }
    }

    Component {
        id: sekaipop

        Rectangle {
            id: stage
            visible: !root.pictured
            color: "#f8eaf4"

            Halo { centerX: 0.22; centerY: 0.28; reach: 0.66; tint: Qt.alpha(root.colors[0], 0.85) }
            Halo { centerX: 0.80; centerY: 0.22; reach: 0.62; tint: Qt.alpha(root.colors[1], 0.82) }
            Halo { centerX: 0.68; centerY: 0.82; reach: 0.64; tint: Qt.alpha(root.colors[2], 0.85) }

            Repeater {
                model: 16

                Rectangle {
                    id: sparkle

                    required property int index
                    readonly property real baseSize: Math.max(6, stage.height * (0.012 + root.scatter(index, 1) * 0.022))
                    readonly property real baseY: root.scatter(index, 3) * stage.height

                    x: root.scatter(index, 2) * stage.width
                    y: baseY
                    width: baseSize
                    height: baseSize
                    radius: index % 2 === 0 ? baseSize / 2 : 3
                    rotation: index % 2 === 0 ? 0 : 45
                    color: Qt.alpha("#ffffff", 0.55)
                    border.width: 1.5
                    border.color: Qt.alpha(root.colors[3], 0.18)

                    SequentialAnimation {
                        running: root.animated && !root.pictured && stage.height > 0
                        loops: Animation.Infinite
                        YAnimator {
                            target: sparkle
                            from: sparkle.baseY
                            to: sparkle.baseY - 14
                            duration: 3800 + root.scatter(sparkle.index, 4) * 3200
                            easing.type: Easing.InOutSine
                        }
                        YAnimator {
                            target: sparkle
                            from: sparkle.baseY - 14
                            to: sparkle.baseY
                            duration: 3800 + root.scatter(sparkle.index, 4) * 3200
                            easing.type: Easing.InOutSine
                        }
                    }
                }
            }
        }
    }

    Component {
        id: petals

        Rectangle {
            id: field

            visible: !root.pictured || root.allowOverlayEffects
            color: root.pictured ? "transparent" : root.colors[0]

            Repeater {
                model: 30

                Rectangle {
                    id: petal

                    required property int index
                    readonly property real size: field.height * (0.006 + Math.pow(root.scatter(index, 1), 3) * 0.020)
                    readonly property real start: root.scatter(index, 2)
                    readonly property real restX: root.scatter(index, 5) * field.width
                    readonly property real restY: start * field.height
                    readonly property real restRotation: root.scatter(index, 6) * 360
                    readonly property real fall: 26000 + root.scatter(index, 3) * 28000
                    readonly property real drift: field.width * (0.02 + root.scatter(index, 4) * 0.05)

                    x: restX
                    y: restY
                    width: size
                    height: size * 0.55
                    topLeftRadius: height
                    bottomRightRadius: height
                    topRightRadius: height * 0.15
                    bottomLeftRadius: height * 0.15
                    rotation: restRotation
                    color: Qt.darker(root.colors[1], 1 + root.scatter(index, 7) * 0.35)
                    opacity: 0.58 + root.scatter(index, 8) * 0.38

                    SequentialAnimation {
                        running: root.animated && field.height > 0
                        loops: Animation.Infinite
                        YAnimator { target: petal; from: petal.restY; to: field.height + petal.size; duration: petal.fall * (1 - petal.start) }
                        YAnimator { target: petal; from: -petal.size; to: petal.restY; duration: petal.fall * petal.start }
                    }

                    SequentialAnimation {
                        running: root.animated && field.height > 0
                        loops: Animation.Infinite
                        XAnimator { target: petal; from: petal.restX; to: petal.restX + petal.drift; duration: 5000 + petal.fall / 8; easing.type: Easing.InOutSine }
                        XAnimator { target: petal; from: petal.restX + petal.drift; to: petal.restX; duration: 5000 + petal.fall / 8; easing.type: Easing.InOutSine }
                    }

                    RotationAnimator {
                        target: petal
                        running: root.animated && field.height > 0
                        loops: Animation.Infinite
                        from: petal.restRotation
                        to: petal.restRotation + 360
                        duration: petal.fall / 3
                    }
                }
            }
        }
    }

    Component {
        id: reticle

        Rectangle {
            id: gridField

            visible: !root.pictured
            color: root.colors[0]

            Canvas {
                anchors.fill: parent
                onPaint: {
                    const context = getContext("2d");
                    context.clearRect(0, 0, width, height);
                    context.strokeStyle = Qt.alpha(root.colors[1], 0.07);
                    context.lineWidth = 1;
                    const step = 36;
                    for (let posX = 0; posX < width; posX += step) {
                        context.beginPath();
                        context.moveTo(posX, 0);
                        context.lineTo(posX, height);
                        context.stroke();
                    }
                    for (let posY = 0; posY < height; posY += step) {
                        context.beginPath();
                        context.moveTo(0, posY);
                        context.lineTo(width, posY);
                        context.stroke();
                    }
                }
                onWidthChanged: requestPaint()
                onHeightChanged: requestPaint()
            }

            Rectangle {
                anchors.centerIn: parent
                width: Math.min(parent.width, parent.height) * 0.44
                height: width
                radius: width / 2
                color: "transparent"
                border.width: 1
                border.color: Qt.alpha(root.colors[1], 0.16)

                Rectangle {
                    anchors.centerIn: parent
                    width: parent.width * 0.66
                    height: width
                    radius: width / 2
                    color: "transparent"
                    border.width: 1
                    border.color: Qt.alpha(root.colors[1], 0.12)
                }

                Rectangle {
                    anchors.centerIn: parent
                    width: 1
                    height: parent.height + 48
                    color: Qt.alpha(root.colors[1], 0.12)
                }

                Rectangle {
                    anchors.centerIn: parent
                    width: parent.width + 48
                    height: 1
                    color: Qt.alpha(root.colors[1], 0.12)
                }
            }
        }
    }
}
