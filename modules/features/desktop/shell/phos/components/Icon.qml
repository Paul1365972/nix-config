import QtQuick
import qs.theme

Text {
    property string name
    property bool filled: false
    property int size: 20

    text: name
    color: Theme.text
    font.family: Theme.iconFamily
    font.pixelSize: size
    font.variableAxes: ({
            "FILL": filled ? 1 : 0,
            "opsz": Math.max(20, Math.min(48, size)),
            "wght": 450
        })
    horizontalAlignment: Text.AlignHCenter
    verticalAlignment: Text.AlignVCenter

    Behavior on color {
        ColorAnimation {
            duration: Theme.durationColor
            easing.type: Easing.OutCubic
        }
    }
}
