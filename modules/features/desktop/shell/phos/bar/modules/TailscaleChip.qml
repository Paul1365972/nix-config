import QtQuick
import qs.theme
import qs.services
import ".."

ReadoutChip {
    shown: Tailscale.available
    icon: Tailscale.exitNode ? "vpn_key" : "hub"
    text: Tailscale.connected ? `${Tailscale.onlineCount}/${Tailscale.totalCount}` : "off"
    widestText: "88/88"
    tint: Tailscale.connected ? Theme.barText : Theme.barMuted

    Component.onCompleted: Tailscale.readers++
    Component.onDestruction: Tailscale.readers--
}
