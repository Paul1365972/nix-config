import QtQuick
import QtQuick.Layouts
import qs.theme

Box {
    id: root

    property alias text: input.text
    property string placeholder
    property bool secret: false
    property string icon
    property alias input: input

    signal accepted(string text)

    implicitHeight: 44
    radius: Theme.radiusFull
    color: Theme.surfaceHigh
    border.width: input.activeFocus ? 2 : 0
    border.color: Theme.accent

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 16
        anchors.rightMargin: 16
        spacing: 10

        Icon {
            visible: root.icon !== ""
            name: root.icon
            size: 20
            color: Theme.textMuted
        }

        TextInput {
            id: input

            Layout.fillWidth: true
            color: Theme.text
            selectionColor: Theme.accent
            selectedTextColor: Theme.accentText
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontBody + 1
            echoMode: root.secret ? TextInput.Password : TextInput.Normal
            passwordCharacter: "•"
            clip: true
            focus: root.visible
            onAccepted: root.accepted(text)

            Txt {
                anchors.fill: parent
                visible: input.text === "" && !input.inputMethodComposing
                text: root.placeholder
                color: Theme.textFaint
                font.pixelSize: Theme.fontBody + 1
            }
        }
    }
}
