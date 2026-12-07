import QtQuick
import QtQuick.Layouts
import qs.theme

ColumnLayout {
    id: root

    property string icon
    property string title
    property string detail

    spacing: 4

    Icon {
        Layout.alignment: Qt.AlignHCenter
        Layout.topMargin: 10
        name: root.icon
        size: 36
        color: Theme.textFaint
    }

    Txt {
        visible: root.title !== ""
        Layout.fillWidth: true
        horizontalAlignment: Text.AlignHCenter
        text: root.title
        font.pixelSize: Theme.fontTitle
        font.weight: Font.DemiBold
    }

    Txt {
        visible: root.detail !== ""
        Layout.fillWidth: true
        Layout.bottomMargin: 10
        horizontalAlignment: Text.AlignHCenter
        wrapMode: Text.Wrap
        text: root.detail
        color: Theme.textMuted
        font.pixelSize: Theme.fontSmall
    }
}
