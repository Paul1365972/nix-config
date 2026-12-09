import QtQuick
import Quickshell.Widgets
import qs.theme

Item {
    id: root

    property string source
    property string fallbackText
    property int size: 36
    property color ringColor: Theme.accent
    property bool speaking: false

    readonly property int haloRingSize: size + 6
    readonly property real haloPeakScale: 1.12
    readonly property int haloReach: Math.ceil((haloRingSize * haloPeakScale - size) / 2)

    implicitWidth: size
    implicitHeight: size

    Item {
        anchors.fill: parent
        opacity: root.speaking ? 1 : 0

        Behavior on opacity { NumberAnimation { duration: Theme.durationFast } }

        Rectangle {
            id: halo
            anchors.centerIn: parent
            width: root.haloRingSize
            height: width
            radius: width / 2
            color: "transparent"
            border.width: 2
            border.color: root.ringColor
            antialiasing: true

            ParallelAnimation {
                running: root.speaking
                loops: Animation.Infinite

                NumberAnimation { target: halo; property: "scale"; from: 0.94; to: root.haloPeakScale; duration: 760; easing.type: Easing.OutCubic }
                NumberAnimation { target: halo; property: "opacity"; from: 0.95; to: 0; duration: 760; easing.type: Easing.InQuad }
            }
        }
    }

    ClippingRectangle {
        anchors.fill: parent
        radius: root.size / 2
        color: Theme.surfaceHigh
        border.width: root.speaking ? 2 : Math.max(1, Theme.borderWidth)
        border.color: root.speaking ? root.ringColor : Theme.frame

        Txt {
            anchors.centerIn: parent
            visible: picture.status !== Image.Ready
            text: root.fallbackText.trim().slice(0, 1).toUpperCase()
            color: Theme.textMuted
            font.pixelSize: Math.round(root.size * 0.42)
            font.weight: Font.ExtraBold
        }

        Image {
            id: picture
            anchors.fill: parent
            source: root.source
            sourceSize: Qt.size(root.size * 2, root.size * 2)
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
        }
    }
}
