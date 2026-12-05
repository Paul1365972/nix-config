_: {
  den.aspects.shell =
    { host, ... }:
    {
      nixos =
        { lib, pkgs, ... }:
        {
          services.greetd = {
            enable = true;
            settings.default_session.command = lib.concatStringsSep " " [
              "env GREETER_USER=${(lib.head (lib.attrValues host.users)).userName} QT_SCALE_FACTOR=1.6"
              "${lib.getExe pkgs.cage} -s --"
              "${lib.getExe pkgs.quickshell} --path ${./phos}/greeter.qml"
            ];
          };

          security.pam.services = {
            greetd.enableGnomeKeyring = true;
            quickshell.enableGnomeKeyring = true;
          };

          hardware.i2c.enable = true;
        };

      user.extraGroups = [ "i2c" ];

      homeManager =
        { pkgs, ... }:
        {
          home.packages = with pkgs; [
            brightnessctl
            ddcutil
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
