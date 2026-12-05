{ den, ... }:
{
  den.hosts.aarch64-linux.darkness.users.paul = { };

  den.aspects.darkness.includes = with den.aspects.darkness.provides; [
    den.aspects.common
    den.aspects.comin
    den.aspects.auto-reboot
    den.aspects.tailscale-auth-key
    den.aspects.openssh
    wireless
    taildrive
    audio
    desktop
  ];
}
