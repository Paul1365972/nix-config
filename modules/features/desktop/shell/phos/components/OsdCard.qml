import QtQuick
import QtQuick.Layouts
import qs.theme

Card {
    id: root

    required property string icon
    required property real level
    property string note
    property string glyph
    property bool muted: false

    readonly property bool announcing: note !== ""
    readonly property color ink: muted ? Theme.error : level > 1 ? Theme.warning : Theme.accentInk

    implicitWidth: announcing ? 320 : 288
    implicitHeight: 50
    radius: Theme.soft ? Theme.radiusFull : Theme.radius

    RowLayout {
        anchors { fill: parent; leftMargin: 18; rightMargin: 20 }
        spacing: 14

        Icon {
            visible: root.glyph === ""
            name: root.icon
            filled: true
            size: 22
            color: root.ink
        }

        Txt {
            visible: root.glyph !== ""
            Layout.preferredWidth: 24
            horizontalAlignment: Text.AlignHCenter
            text: root.glyph
            color: Theme.accentInk
            font.pixelSize: Theme.fontTitle + 2
            font.weight: Font.Bold
        }

        Txt {
            visible: root.announcing
            Layout.fillWidth: true
            text: root.note
            font.weight: Font.Medium
        }

        LevelMeter {
            visible: !root.announcing
            Layout.fillWidth: true
            fraction: root.muted ? 0 : root.level
            tint: root.ink
        }

        Readout {
            visible: !root.announcing
            template: "100%"
            horizontalAlignment: Text.AlignRight
            text: root.muted ? "Off" : Math.round(root.level * 100) + "%"
            color: root.muted || root.level > 1 ? root.ink : Theme.text
            font.weight: Font.DemiBold
        }
    }
}
