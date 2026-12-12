import QtQuick
import qs.services
import ".."

ReadoutChip {
    available: ScreenTime.answered
    unavailableReason: ScreenTime.failure || "Waiting for ActivityWatch"
    text: ScreenTime.format(ScreenTime.todaySeconds)
    template: "00h 00m"

    Subscription { active: slot.live; onAdjust: delta => ScreenTime.readers += delta }
}
