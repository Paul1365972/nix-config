{ den, inputs, ... }:
{
  den.hosts.aarch64-linux.darkness.users.paul = { };

  den.aspects.darkness = {
    includes = with den.aspects.darkness.provides; [
      den.aspects.common
      den.aspects.comin
      den.aspects.auto-reboot
      den.aspects.tailscale-auth-key
      den.aspects.openssh
      den.aspects.rpi
      wireless
      taildrive
      audio
      desktop
    ];

    nixos = {
      imports = with inputs.nixos-raspberrypi.nixosModules; [
        raspberry-pi-5.base
        raspberry-pi-5.display-vc4
        raspberry-pi-5.bluetooth
      ];
    };
  };
}
