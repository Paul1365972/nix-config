import QtQuick
import QtQuick.Layouts
import qs.theme

RowLayout {
    id: root

    property string text
    property string detail

    readonly property bool crisp: Theme.borderWidth > 1

    spacing: 8

    Rectangle {
        Layout.preferredWidth: label.implicitWidth + (root.crisp ? 18 : 10)
        Layout.preferredHeight: 20
        radius: Theme.radiusFull
        color: root.crisp ? Theme.text : "transparent"

        Rectangle {
            visible: !root.crisp
            anchors.verticalCenter: parent.verticalCenter
            width: 3
            height: 12
            radius: Theme.radiusFull
            color: Theme.accent
        }

        Txt {
            id: label
            anchors { right: parent.right; rightMargin: root.crisp ? 9 : 0; verticalCenter: parent.verticalCenter }
            text: root.text.toUpperCase()
            color: root.crisp ? Theme.surface : Theme.textMuted
            font.pixelSize: 11
            font.weight: Font.ExtraBold
            font.letterSpacing: 1.3
        }
    }

    Rectangle {
        Layout.fillWidth: true
        Layout.preferredHeight: root.crisp ? 2 : 1
        radius: Theme.radiusFull
        color: root.crisp ? Qt.alpha(Theme.frame, 0.3) : Theme.outline
    }

    Txt {
        visible: root.detail !== ""
        Layout.maximumWidth: root.width * 0.55
        text: root.detail
        color: Theme.textFaint
        font.pixelSize: Theme.fontSmall
        font.weight: Font.DemiBold
    }
}
