pragma ComponentBehavior: Bound

import QtQuick
import qs.theme

Flow {
    id: root

    property var entries: []
    property string currentKey: ""

    signal picked(var entry)

    spacing: 6

    Repeater {
        model: root.entries

        MouseArea {
            id: entry

            required property var modelData
            readonly property bool current: modelData.key === root.currentKey
            readonly property color ink: current ? Theme.accentInk : containsMouse ? Theme.text : Theme.textFaint

            implicitWidth: row.implicitWidth + 12
            implicitHeight: 24
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.picked(modelData)

            Row {
                id: row
                anchors.centerIn: parent
                spacing: 6

                Box {
                    anchors.verticalCenter: parent.verticalCenter
                    width: 18
                    height: 18
                    radius: Theme.radiusSmall
                    color: entry.current ? Theme.accent : Theme.surfaceHigh
                    border.width: Theme.borderWidth > 1 ? 1.5 : 0
                    border.color: Theme.frame

                    Txt {
                        anchors.centerIn: parent
                        text: entry.modelData.prefix
                        color: entry.current ? Theme.accentText : Theme.textMuted
                        font.pixelSize: Theme.fontSmall
                        font.weight: Font.Bold
                    }
                }

                Txt {
                    anchors.verticalCenter: parent.verticalCenter
                    text: entry.modelData.label
                    color: entry.ink
                    font.pixelSize: Theme.fontSmall
                    font.weight: Font.Medium
                }
            }
        }
    }
}
