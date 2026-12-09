import QtQuick
import Quickshell.Widgets
import qs.theme

Item {
    id: root

    property string source
    property string fallbackText
    property string label: fallbackText.trim().slice(0, 1).toUpperCase()
    property int size: 36
    property color ringColor: Theme.accentInk
    property bool speaking: false
    property int ringGap: 2
    property int ringWidth: 2
    property bool ringEmerges: false

    readonly property int ringReach: ringGap + ringWidth

    implicitWidth: size
    implicitHeight: size

    Rectangle {
        id: ring

        property real presence: root.speaking ? 1 : 0
        readonly property real travel: root.ringEmerges ? presence : 1

        anchors.centerIn: parent
        width: root.size + 2 * root.ringReach * travel
        height: width
        radius: width / 2
        color: "transparent"
        border.width: root.ringWidth
        border.color: root.ringColor
        opacity: presence
        visible: presence > 0
        antialiasing: true

        Behavior on presence {
            id: envelope

            NumberAnimation {
                duration: envelope.targetValue > 0 ? Theme.durationFast : Theme.durationSlow
                easing.type: envelope.targetValue > 0 ? Easing.OutCubic : Easing.InOutQuad
            }
        }
    }

    ClippingRectangle {
        anchors.fill: parent
        radius: root.size / 2
        color: Theme.surfaceHigh
        border.width: Math.max(1, Theme.borderWidth)
        border.color: Theme.frame

        Txt {
            anchors.centerIn: parent
            visible: picture.status === Image.Null || picture.status === Image.Error
            text: root.label
            color: Theme.textMuted
            font.pixelSize: Math.round(root.size * 0.42)
            font.weight: Font.ExtraBold
        }

        Image {
            id: picture
            anchors.fill: parent
            source: root.source
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            mipmap: true
            opacity: status === Image.Ready ? 1 : 0

            Behavior on opacity { NumberAnimation { duration: Theme.durationFast; easing.type: Easing.OutCubic } }
        }
    }
}
