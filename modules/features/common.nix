{ den, ... }:
{
  den.aspects.common = {
    includes = with den.aspects; [
      sops
      mutable-settings
    ];

    nixos =
      { pkgs, lib, ... }:
      {
        nixpkgs.config.allowUnfree = true;
        home-manager.useGlobalPkgs = true;
        home-manager.useUserPackages = true;

        time.timeZone = lib.mkDefault "Europe/Berlin";
        i18n.defaultLocale = "en_US.UTF-8";

        nix = {
          package = pkgs.nixVersions.latest;
          channel.enable = false;
          settings = {
            flake-registry = "";
            experimental-features = [
              "nix-command"
              "flakes"
            ];
            auto-optimise-store = true;
            substituters = [ "https://nix-community.cachix.org" ];
            trusted-public-keys = [
              "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
            ];
            allowed-users = [ "@wheel" ];
          };
          gc = {
            automatic = true;
            dates = "weekly";
            options = "--delete-older-than 7d";
          };
        };

        programs.nh.enable = true;

        environment.systemPackages = with pkgs; [
          # nh auto-detects nom and pipes build output through it when present.
          nix-output-monitor
          vim
          git
          curl
          wget
          iw
          usbutils
          pciutils
          lsof
        ];
      };

    homeManager.programs.nix-your-shell.enable = true;
  };
}
