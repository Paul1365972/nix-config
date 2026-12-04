{ den, ... }:
{
  den.hosts.x86_64-linux.phos.users.paul = { };

  den.aspects.phos = {
    includes = with den.aspects; [
      common
      comin
      binfmt
      hardening
      network-performance
      zswap
      power
      hyprland-desktop
      secure-boot
    ];

    nixos = {
      boot.loader.efi.canTouchEfiVariables = true;

      networking.networkmanager.enable = true;
    };
  };
}
