import QtQuick
import qs.services
import ".."

ReadoutChip {
    available: ScreenTime.answered
    unavailableReason: ScreenTime.failure || "Waiting for ActivityWatch"
    text: ScreenTime.format(ScreenTime.todaySeconds)
    template: "00h 00m"

    Component.onCompleted: ScreenTime.readers++
    Component.onDestruction: ScreenTime.readers--
}
