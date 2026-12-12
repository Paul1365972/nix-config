import QtQuick
import qs.theme
import qs.services
import ".."

ReadoutChip {
    available: Deploy.available
    unavailableReason: "The comin agent does not answer"
    idle: Deploy.attention === ""
    idleReason: "Appears while a deploy runs or needs you"
    icon: Deploy.face.icon
    text: Deploy.face.notice ?? Deploy.face.label
    tint: Deploy.face.severity === "calm" ? Theme.barText : Deploy.tint
    spinning: Deploy.running

    Subscription { active: slot.live; onAdjust: delta => Deploy.readers += delta }
}
