import QtQuick
import QtQuick.Layouts
import qs.theme

Box {
    id: root

    property string label
    property string value
    property string unit
    property string tone: ""

    readonly property var tints: ({ warning: Theme.warning, error: Theme.error })

    Layout.fillWidth: true
    implicitWidth: 80
    implicitHeight: 50
    radius: Theme.radiusSmall
    color: tints[tone] !== undefined ? Qt.tint(Theme.surfaceHigh, Qt.alpha(tints[tone], 0.34)) : Theme.surfaceHigh
    border.width: Theme.borderWidth > 1 ? Theme.borderWidth : 0
    border.color: Theme.frame

    Column {
        anchors { left: parent.left; right: parent.right; verticalCenter: parent.verticalCenter; leftMargin: 10; rightMargin: 6 }

        Txt {
            width: parent.width
            text: root.label.toUpperCase()
            color: Theme.textMuted
            font.pixelSize: 9
            font.weight: Font.ExtraBold
            font.letterSpacing: 1
        }

        Row {
            spacing: 3

            Txt {
                id: figure
                text: root.value
                font.pixelSize: Theme.fontBody + 2
                font.weight: Font.Bold
            }

            Txt {
                anchors.baseline: figure.baseline
                text: root.unit
                color: Theme.textMuted
                font.pixelSize: Theme.fontSmall - 1
                font.weight: Font.DemiBold
            }
        }
    }
}
