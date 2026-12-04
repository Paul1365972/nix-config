import QtQuick
import QtQuick.Shapes
import qs.theme

Item {
    id: root

    property Scheme scheme: Theme.scheme
    property bool grain: true

    Box {
        anchors.fill: parent
        radius: 0
        color: root.scheme.dark ? Qt.darker(root.scheme.background, 1.25) : root.scheme.background
    }

    Glow {
        centerXFraction: 0.16
        centerYFraction: 0.2
        reach: 0.62
        strength: root.scheme.dark ? 0.5 : 0.7
        tint: root.scheme.glows[0]
    }

    Glow {
        centerXFraction: 0.9
        centerYFraction: 0.88
        reach: 0.58
        strength: root.scheme.dark ? 0.42 : 0.65
        tint: root.scheme.glows[1]
    }

    Glow {
        centerXFraction: 0.74
        centerYFraction: 0.14
        reach: 0.34
        strength: root.scheme.dark ? 0.3 : 0.55
        tint: root.scheme.glows[2]
    }

    Image {
        id: noise

        anchors.fill: parent
        visible: root.grain && source !== ""
        fillMode: Image.Tile
        opacity: root.scheme.dark ? 0.05 : 0.035
        smooth: false
    }

    Canvas {
        id: noiseCanvas

        width: 128
        height: 128
        visible: false
        onPaint: {
            const context = getContext("2d");
            const image = context.createImageData(width, height);
            for (let index = 0; index < image.data.length; index += 4) {
                const value = Math.random() * 255;
                image.data[index] = value;
                image.data[index + 1] = value;
                image.data[index + 2] = value;
                image.data[index + 3] = 255;
            }
            context.drawImage(image, 0, 0);
            noise.source = toDataURL("image/png");
        }
        Component.onCompleted: {
            if (root.grain)
                requestPaint();
        }
    }

    component Glow: Shape {
        id: glow

        property real centerXFraction
        property real centerYFraction
        property real reach
        property real strength
        property color tint

        anchors.fill: parent

        Behavior on tint {
            ColorAnimation {
                duration: Theme.durationColor * 2
                easing.type: Easing.InOutCubic
            }
        }

        ShapePath {
            strokeColor: "transparent"
            fillGradient: RadialGradient {
                centerX: glow.width * glow.centerXFraction
                centerY: glow.height * glow.centerYFraction
                centerRadius: Math.max(glow.width, glow.height) * glow.reach
                focalX: centerX
                focalY: centerY

                GradientStop {
                    position: 0
                    color: Qt.alpha(glow.tint, glow.strength)
                }
                GradientStop {
                    position: 0.45
                    color: Qt.alpha(glow.tint, glow.strength * 0.38)
                }
                GradientStop {
                    position: 1
                    color: Qt.alpha(glow.tint, 0)
                }
            }

            startX: 0
            startY: 0
            PathLine {
                x: glow.width
                y: 0
            }
            PathLine {
                x: glow.width
                y: glow.height
            }
            PathLine {
                x: 0
                y: glow.height
            }
            PathLine {
                x: 0
                y: 0
            }
        }
    }
}
