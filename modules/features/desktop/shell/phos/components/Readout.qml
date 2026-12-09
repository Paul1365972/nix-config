import QtQuick
import qs.theme

Item {
    id: root

    property string text
    property string template: text.replace(/\d/g, "0")
    property color color: Theme.text
    property alias font: label.font
    property alias horizontalAlignment: label.horizontalAlignment

    implicitWidth: Math.max(Math.ceil(metrics.advanceWidth), label.implicitWidth)
    implicitHeight: label.implicitHeight

    TextMetrics {
        id: metrics
        text: root.template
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
