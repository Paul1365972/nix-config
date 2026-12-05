pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Shapes
import qs.theme

Item {
    id: root

    property var rice: Theme.rice
    property bool animated: false
    property bool pictured: false
    readonly property var colors: rice.backdropColors

    function scatter(index: int, salt: int): real {
        const value = Math.sin(index * 127.1 + salt * 311.7) * 43758.5453;
        return value - Math.floor(value);
    }

    clip: true

    Loader {
        anchors.fill: parent
        sourceComponent: ({ glow: glow, petals: petals, night: night })[root.rice.backdrop]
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
            color: Qt.darker(Qt.color(root.rice.background), 1.25)

            Halo { centerX: 0.16; centerY: 0.20; reach: 0.62; tint: Qt.alpha(root.colors[0], 0.5) }
            Halo { centerX: 0.90; centerY: 0.88; reach: 0.58; tint: Qt.alpha(root.colors[1], 0.42) }
            Halo { centerX: 0.74; centerY: 0.14; reach: 0.34; tint: Qt.alpha(root.colors[2], 0.3) }
        }
    }

    Component {
        id: petals

        Rectangle {
            id: field

            color: root.pictured ? "transparent" : root.colors[0]

            Repeater {
                model: 34

                Rectangle {
                    id: petal

                    required property int index
                    readonly property real size: field.height * (0.006 + Math.pow(root.scatter(index, 1), 3) * 0.022)
                    readonly property real start: root.scatter(index, 2)
                    readonly property real restX: root.scatter(index, 5) * field.width
                    readonly property real restY: start * field.height
                    readonly property real restRotation: root.scatter(index, 6) * 360
                    readonly property real fall: 26000 + root.scatter(index, 3) * 30000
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
                    color: Qt.darker(root.colors[1], 1 + root.scatter(index, 7) * 0.4)
                    opacity: 0.6 + root.scatter(index, 8) * 0.4

                    SequentialAnimation {
                        running: root.animated
                        loops: Animation.Infinite
                        YAnimator { target: petal; from: petal.restY; to: field.height + petal.size; duration: petal.fall * (1 - petal.start) }
                        YAnimator { target: petal; from: -petal.size; to: petal.restY; duration: petal.fall * petal.start }
                    }

                    SequentialAnimation {
                        running: root.animated
                        loops: Animation.Infinite
                        XAnimator { target: petal; from: petal.restX; to: petal.restX + petal.drift; duration: 5000 + petal.fall / 8; easing.type: Easing.InOutSine }
                        XAnimator { target: petal; from: petal.restX + petal.drift; to: petal.restX; duration: 5000 + petal.fall / 8; easing.type: Easing.InOutSine }
                    }

                    RotationAnimator {
                        target: petal
                        running: root.animated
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
        id: night

        Rectangle {
            id: sky

            visible: !root.pictured
            color: root.colors[0]

            Repeater {
                model: 90

                Rectangle {
                    id: star

                    required property int index
                    readonly property bool bright: index % 9 === 0

                    x: Math.round(root.scatter(index, 1) * sky.width)
                    y: Math.round(root.scatter(index, 2) * sky.height)
                    width: Math.max(1, Math.round(sky.height * (bright ? 0.004 : 0.002)))
                    height: width
                    color: bright ? root.colors[1] : root.colors[2]

                    SequentialAnimation {
                        running: root.animated && star.bright && !root.pictured
                        loops: Animation.Infinite
                        PauseAnimation { duration: root.scatter(star.index, 3) * 6000 }
                        OpacityAnimator { target: star; from: 1; to: 0.15; duration: 1800 }
                        OpacityAnimator { target: star; from: 0.15; to: 1; duration: 1800 }
                    }
                }
            }

            Rectangle {
                id: moon

                x: sky.width * 0.74
                y: sky.height * 0.14
                width: sky.height * 0.26
                height: width
                radius: width / 2
                color: root.colors[1]

                Rectangle {
                    x: parent.width * 0.2
                    y: -parent.height * 0.08
                    width: parent.width
                    height: width
                    radius: width / 2
                    color: root.colors[0]
                }
            }
        }
    }
}
