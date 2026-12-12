{ den, ... }:
{
  den.hosts.x86_64-linux.zerotwo.users.paul = { };
  den.aspects.zerotwo.includes = with den.aspects.zerotwo.provides; [
    den.aspects.common
    den.aspects.comin
    den.aspects.auto-reboot
    den.aspects.hardening
    den.aspects.network-performance
    den.aspects.wired-network
    den.aspects.closed-lid
    den.aspects.tailscale-ssh
    den.aspects.openssh
    den.aspects.development
    desktop
    nvidia
    t3-server
  ];
}
