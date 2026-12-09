import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets
import qs.theme

MouseArea {
    id: root

    required property var modelData
    required property int index
    property bool current: false
    property int leadingWidth: 34

    readonly property real pixelRatio: QsWindow.window?.devicePixelRatio ?? 1
    readonly property bool pictured: modelData.picture !== undefined
    readonly property bool drawn: picture.status === Image.Ready || themed.status === Image.Ready

    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 12
        anchors.rightMargin: 12
        spacing: 14

        Item {
            Layout.preferredWidth: root.leadingWidth
            Layout.preferredHeight: root.pictured ? Math.round(root.leadingWidth * 2 / 3) : 34

            ClippingRectangle {
                anchors.fill: parent
                visible: root.pictured
                radius: Theme.radiusSmall
                color: Theme.surfaceHigh
                border.width: Theme.borderWidth > 1 ? Theme.borderWidth : 1
                border.color: Theme.borderWidth > 1 ? Theme.frame : Theme.outline

                Image {
                    id: picture
                    anchors.fill: parent
                    source: root.modelData.picture ?? ""
                    sourceSize: Qt.size(Math.round(width * root.pixelRatio), Math.round(height * root.pixelRatio))
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                }
            }

            IconImage {
                id: themed
                anchors.centerIn: parent
                width: 34
                height: 34
                visible: status === Image.Ready
                source: root.modelData.image !== undefined ? Quickshell.iconPath(root.modelData.image, true) : ""
                asynchronous: true
            }

            Icon {
                anchors.centerIn: parent
                visible: !root.drawn && root.modelData.glyph === undefined
                name: root.modelData.icon ?? "apps"
                size: root.pictured ? 20 : 26
                color: root.pictured ? Theme.textFaint : Theme.accentInk
            }

            Glyph {
                anchors.centerIn: parent
                visible: root.modelData.glyph !== undefined
                text: root.modelData.glyph ?? ""
                font.pixelSize: 26
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 1

            Txt {
                Layout.fillWidth: true
                text: root.modelData.title
                font.pixelSize: Theme.fontBody + 1
                font.weight: Font.Medium
            }

            Txt {
                Layout.fillWidth: true
                visible: text !== ""
                text: root.modelData.detail ?? ""
                color: Theme.textMuted
                font.pixelSize: Theme.fontSmall
            }
        }

        Txt {
            visible: text !== ""
            text: (root.modelData.tag ?? "").toUpperCase()
            color: Theme.textFaint
            font.pixelSize: 10
            font.weight: Font.Bold
            font.letterSpacing: 1.1
        }

        Icon {
            opacity: root.current ? 1 : 0
            name: "keyboard_return"
            size: 18
            color: Theme.textFaint
        }
    }
}
