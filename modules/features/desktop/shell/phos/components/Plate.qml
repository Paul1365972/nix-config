import QtQuick
import QtQuick.Layouts
import Quickshell.Widgets
import qs.theme

Item {
    id: root

    property string title
    property string subtitle
    property color tint: Theme.bannerTint
    property bool halftone: Theme.look.artwork === "print"
    default property alias content: body.data

    readonly property bool crisp: Theme.borderWidth > 1
    readonly property bool bright: tint.r * 0.299 + tint.g * 0.587 + tint.b * 0.114 > 0.55
    readonly property color ink: bright === Theme.light ? Theme.text : Theme.background
    readonly property color inkMuted: Qt.alpha(ink, 0.7)
    readonly property color paper: bright === Theme.light ? Theme.surface : Theme.text

    implicitWidth: 320
    implicitHeight: layout.implicitHeight + 24

    Behavior on tint { ColorAnimation { duration: Theme.durationColor; easing.type: Easing.OutCubic } }

    ClippingRectangle {
        anchors.fill: parent
        radius: Theme.radius
        color: root.tint
        border.width: Theme.borderWidth
        border.color: root.crisp ? Theme.frame : Theme.outline

        Rectangle {
            visible: !root.crisp
            anchors.fill: parent
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0.35; color: "transparent" }
                GradientStop { position: 1; color: Qt.alpha(Theme.accent, 0.16) }
            }
        }

        Canvas {
            id: dots

            readonly property int pitch: 9

            visible: root.halftone
            anchors { right: parent.right; top: parent.top; bottom: parent.bottom }
            width: Math.min(parent.width * 0.6, 210)
            opacity: 0.17

            onWidthChanged: requestPaint()
            onHeightChanged: requestPaint()
            onVisibleChanged: requestPaint()
            onPaint: {
                const context = getContext("2d");
                context.reset();
                context.fillStyle = root.ink.toString();
                for (let row = 0; (row - 1) * pitch < height; row++) {
                    for (let column = 0; (column - 1) * pitch < width; column++) {
                        const centerX = column * pitch + (row % 2) * pitch / 2;
                        const reach = Math.min(1, centerX / width);
                        const dotRadius = pitch * 0.42 * reach * reach;
                        if (dotRadius < 0.35)
                            continue;
                        context.beginPath();
                        context.arc(centerX, row * pitch, dotRadius, 0, Math.PI * 2);
                        context.fill();
                    }
                }
            }

            Connections {
                target: root
                function onInkChanged(): void { dots.requestPaint(); }
            }
        }
    }

    ColumnLayout {
        id: layout
        anchors { left: parent.left; right: parent.right; top: parent.top; margins: 12 }
        spacing: 8

        RowLayout {
            visible: root.title !== "" || root.subtitle !== ""
            Layout.fillWidth: true
            spacing: 10

            Txt {
                Layout.fillWidth: true
                text: root.title.toUpperCase()
                color: root.ink
                font.pixelSize: Theme.fontSmall
                font.weight: Font.ExtraBold
                font.letterSpacing: 1.4
            }

            Txt {
                Layout.maximumWidth: layout.width * 0.6
                text: root.subtitle
                color: root.inkMuted
                font.pixelSize: Theme.fontSmall
                font.weight: Font.DemiBold
            }
        }

        ColumnLayout {
            id: body
            visible: children.length > 0
            Layout.fillWidth: true
            spacing: 8
        }
    }
}
