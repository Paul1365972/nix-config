import QtQuick
import QtQuick.Layouts
import qs.theme

RowLayout {
    id: root

    property real value: 0
    property string icon
    property string label
    property bool muted: false
    property bool canMute: true

    signal moved(real value)
    signal iconClicked

    spacing: 10

    IconButton {
        icon: root.icon
        filled: true
        enabled: root.canMute
        keyboard: true
        Accessible.name: root.muted ? "Unmute" : "Mute"
        iconColor: root.muted ? Theme.error : Theme.text
        onClicked: root.iconClicked()
    }

    TrackSlider {
        Layout.fillWidth: true
        value: root.value
        label: root.label
        description: percent.text
        tint: root.muted ? Theme.textFaint : Theme.accentInk
        onMoved: value => root.moved(value)
    }

    Txt {
        id: percent
        Layout.preferredWidth: 42
        horizontalAlignment: Text.AlignRight
        text: Math.round(root.value * 100) + "%"
        font.pixelSize: Theme.fontSmall
        color: Theme.textMuted
    }
}
