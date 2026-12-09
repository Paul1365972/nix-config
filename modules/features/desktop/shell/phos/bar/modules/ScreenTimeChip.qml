import QtQuick
import qs.services
import ".."

ReadoutChip {
    shown: ScreenTime.answered || !interactive
    text: ScreenTime.answered ? ScreenTime.format(ScreenTime.todaySeconds) : "--"
    template: "00h 00m"

    Component.onCompleted: ScreenTime.readers++
    Component.onDestruction: ScreenTime.readers--
}
