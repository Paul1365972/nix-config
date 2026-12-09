import QtQuick
import qs.theme
import qs.services
import ".."

ReadoutChip {
    available: Tailscale.available
    unavailableReason: "Tailscale does not answer"
    icon: Tailscale.exitNode ? "vpn_key" : "hub"
    text: Tailscale.connected ? `${Tailscale.onlineCount}/${Tailscale.totalCount}` : "off"
    template: "00/00"
    tint: Tailscale.connected ? Theme.barText : Theme.barMuted

    Component.onCompleted: Tailscale.readers++
    Component.onDestruction: Tailscale.readers--
}
