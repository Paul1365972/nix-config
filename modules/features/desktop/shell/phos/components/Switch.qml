import QtQuick
import qs.theme

MouseArea {
    id: root

    property bool checked: false

    signal toggled(bool checked)

    implicitWidth: 46
    implicitHeight: 26
    cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
    opacity: enabled ? 1 : 0.4
    onClicked: toggled(!checked)

    Box {
        anchors.fill: parent
        radius: height / 2
        color: root.checked ? Theme.accent : Theme.surfaceHigh
        border.width: root.checked ? 0 : 1
        border.color: Theme.outline

        Rectangle {
            width: parent.height - 8
            height: width
            radius: width / 2
            anchors.verticalCenter: parent.verticalCenter
            x: root.checked ? parent.width - width - 4 : 4
            color: root.checked ? Theme.onAccent : Theme.textMuted

            Behavior on x {
                NumberAnimation {
                    duration: Theme.duration
                    easing.type: Easing.OutBack
                    easing.overshoot: 1.5
                }
            }
        }
    }
}
