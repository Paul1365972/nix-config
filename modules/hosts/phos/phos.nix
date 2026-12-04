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
      nix-development
      rust
      workstation-applications
      files
      media
      workstation-tools
      workstation-services
      activitywatch
      synology-drive
      sunshine
      tailscale
    ];

    nixos = {
      boot.loader.efi.canTouchEfiVariables = true;

      networking.networkmanager.enable = true;
      services.fprintd.enable = false;
      users.users.paul.extraGroups = [
        "networkmanager"
        "wireshark"
      ];
    };
  };
}
