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

    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 12
        anchors.rightMargin: 12
        spacing: 14

        Item {
            Layout.preferredWidth: 34
            Layout.preferredHeight: 34

            IconImage {
                anchors.fill: parent
                visible: root.modelData.image !== undefined
                source: root.modelData.image !== undefined ? Quickshell.iconPath(root.modelData.image, "application-x-executable") : ""
                asynchronous: true
            }

            Icon {
                anchors.centerIn: parent
                visible: root.modelData.icon !== undefined
                name: root.modelData.icon ?? ""
                size: 26
                color: Theme.accentInk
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
