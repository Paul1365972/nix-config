import QtQuick
import qs.theme

Item {
    id: root

    property string text
    property color color: Theme.text

    implicitWidth: Math.ceil(widest.advanceWidth)
    implicitHeight: label.implicitHeight

    TextMetrics {
        id: widest
        text: root.text.replace(/\d/g, "0")
        font: label.font
    }

    Txt {
        id: label
        anchors.fill: parent
        horizontalAlignment: Text.AlignHCenter
        elide: Text.ElideNone
        text: root.text
        color: root.color
        font.pixelSize: Theme.fontSmall + 1
        font.weight: Font.Bold
        font.features: ({ "tnum": 1 })
    }
}
