import QtQuick
import Quickshell.Widgets
import qs.theme

ClippingRectangle {
    id: root

    property alias source: picture.source
    property string fallbackText
    property int size: 36

    implicitWidth: size
    implicitHeight: size
    radius: size / 2
    color: Theme.surfaceHigh

    Txt {
        anchors.centerIn: parent
        visible: picture.status !== Image.Ready
        text: root.fallbackText.trim().slice(0, 1).toUpperCase()
        color: Theme.textMuted
        font.pixelSize: Math.round(root.size * 0.46)
        font.weight: Font.DemiBold
    }

    Image {
        id: picture
        anchors.fill: parent
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        mipmap: true
    }
}
