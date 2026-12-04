import QtQuick
import qs.theme

Rectangle {
    color: Theme.surface
    radius: Theme.radius

    Behavior on color {
        ColorAnimation {
            duration: Theme.durationColor
            easing.type: Easing.OutCubic
        }
    }

    Behavior on border.color {
        ColorAnimation {
            duration: Theme.durationColor
            easing.type: Easing.OutCubic
        }
    }
}
