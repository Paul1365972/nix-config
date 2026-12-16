{ den, ... }:
{
  den.hosts.x86_64-linux.saber.users.paul = { };
  den.aspects.saber.includes = with den.aspects.saber.provides; [
    den.aspects.common
    den.aspects.comin
    den.aspects.auto-reboot
    den.aspects.hardening
    den.aspects.network-performance
    den.aspects.wired-network
    den.aspects.closed-lid
    den.aspects.tailscale-auth-key
    den.aspects.openssh
    postgresql
    cloudflared
    caddy
    matrix
    element
    matrix-bridges
    chat-mcp
    html-share
    jellyfin
    mosquitto
    zigbee2mqtt
    home-assistant
    llm-gateway
    homepage
  ];
}
