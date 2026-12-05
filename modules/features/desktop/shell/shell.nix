_: {
  den.aspects.shell = {
    nixos.security.pam.services.quickshell.enableGnomeKeyring = true;

    homeManager = { pkgs, ... }: {
      home.packages = with pkgs; [
        brightnessctl
        cava
        cliphist
        hyprsunset
        libqalculate
        wl-clipboard
      ];

      programs.quickshell = {
        enable = true;
        configs.phos = ./phos;
        activeConfig = "phos";
        systemd.enable = true;
      };
    };
  };
}
