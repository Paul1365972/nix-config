import QtQuick
import QtQuick.Layouts
import qs.theme

RowLayout {
    id: root

    property string icon
    property bool iconFilled: false
    property color iconTint: Theme.text
    property color tileFill: Theme.surfaceHigh
    property string title
    property string detail
    property string tone: ""
    property alias tile: tile.data

    height: 48
    spacing: 10

    Box {
        id: tile
        implicitWidth: 36
        implicitHeight: 36
        radius: Theme.radiusSmall
        color: root.tileFill
        border.width: Theme.borderWidth > 1 ? Theme.borderWidth : 0
        border.color: Theme.frame

        Icon {
            visible: root.icon !== ""
            anchors.centerIn: parent
            name: root.icon
            size: 19
            filled: root.iconFilled
            color: root.iconTint
        }
    }

    ColumnLayout {
        Layout.fillWidth: true
        spacing: 0

        Txt {
            Layout.fillWidth: true
            text: root.title
            font.weight: Font.DemiBold
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 6

            StateMark {
                visible: root.tone !== ""
                tone: root.tone
            }

            Txt {
                Layout.fillWidth: true
                text: root.detail
                color: Theme.textMuted
                font.pixelSize: Theme.fontSmall
            }
        }
    }
}
