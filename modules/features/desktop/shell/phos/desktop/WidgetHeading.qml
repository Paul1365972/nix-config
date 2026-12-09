import QtQuick
import QtQuick.Layouts
import qs.theme
import qs.components

RowLayout {
    id: root

    property string icon
    property string title
    property string detail
    property string badge
    property color badgeTint: Theme.surfaceHigh

    spacing: 8

    Rectangle {
        implicitWidth: 26
        implicitHeight: 26
        radius: Theme.radiusSmall
        color: Theme.bannerTint
        border.width: Math.max(1, Theme.borderWidth)
        border.color: Theme.frame

        Icon {
            anchors.centerIn: parent
            name: root.icon
            size: 16
            color: Theme.bannerInk
        }
    }

    ColumnLayout {
        Layout.fillWidth: true
        spacing: -2

        Txt {
            Layout.fillWidth: true
            text: root.title
            font.weight: Font.ExtraBold
        }

        Txt {
            Layout.fillWidth: true
            text: root.detail
            color: Theme.textMuted
            font.pixelSize: Theme.fontSmall - 2
        }
    }

    Box {
        visible: root.badge !== ""
        implicitWidth: badgeLabel.implicitWidth + 16
        implicitHeight: 22
        radius: Theme.radiusFull
        color: root.badgeTint
        border.width: Theme.borderWidth > 1 ? Theme.borderWidth : 0
        border.color: Theme.frame

        Readout {
            id: badgeLabel
            anchors.centerIn: parent
            text: root.badge
            font.pixelSize: Theme.fontSmall - 1
            font.weight: Font.Bold
        }
    }
}
