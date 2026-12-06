import QtQuick
import qs.theme

Item {
    id: root

    property string text
    property color fill: Theme.accent
    property color ink: Theme.accentText
    property real angle: -6

    implicitWidth: label.implicitWidth + 18
    implicitHeight: label.implicitHeight + 8
    rotation: angle

    onTextChanged: pop.restart()

    Rectangle {
        visible: Theme.hardShadow > 0
        y: 2
        width: parent.width
        height: parent.height
        radius: face.radius
        color: root.ink
        antialiasing: true
    }

    Rectangle {
        id: face
        anchors.fill: parent
        radius: Theme.radiusSmall
        color: root.fill
        border.width: Math.max(1.5, Theme.borderWidth)
        border.color: root.ink
        antialiasing: true

        Behavior on color { ColorAnimation { duration: Theme.durationColor; easing.type: Easing.OutCubic } }
    }

    Text {
        id: label
        anchors.centerIn: parent
        text: root.text.toUpperCase()
        textFormat: Text.PlainText
        color: root.ink
        font.family: Theme.fontFamily
        font.pixelSize: 11
        font.weight: Font.Black
        font.letterSpacing: 0.9
    }

    NumberAnimation {
        id: pop
        target: root
        property: "scale"
        from: 1.2
        to: 1
        duration: Theme.durationSlow
        easing.type: Easing.OutBack
        easing.overshoot: 1.6
    }
}
