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

    Subscription { active: slot.live; onAdjust: delta => Tailscale.readers += delta }
}
