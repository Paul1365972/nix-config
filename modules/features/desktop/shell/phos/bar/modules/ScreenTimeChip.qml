import QtQuick
import qs.services
import ".."

ReadoutChip {
    shown: ScreenTime.answered || !interactive
    text: ScreenTime.answered ? ScreenTime.format(ScreenTime.todaySeconds) : "--"
    widestText: "88h 88m"

    Component.onCompleted: ScreenTime.readers++
    Component.onDestruction: ScreenTime.readers--
}
