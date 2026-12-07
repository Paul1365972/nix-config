import QtQuick
import qs.theme
import qs.services
import ".."

ReadoutChip {
    shown: Deploy.attention !== ""
    icon: Deploy.face.icon
    text: Deploy.face.notice ?? Deploy.face.label
    tint: Deploy.face.severity === "calm" ? Theme.barText : Deploy.tint
    spinning: Deploy.running

    Component.onCompleted: Deploy.readers++
    Component.onDestruction: Deploy.readers--
}
