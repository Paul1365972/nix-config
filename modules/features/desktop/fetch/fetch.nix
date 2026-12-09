_: {
  den.aspects.fetch.homeManager =
    { config, pkgs, ... }:
    let
      state = "${config.xdg.stateHome}/phos";
      lookName = pkgs.writeShellApplication {
        name = "phos-look-name";
        runtimeInputs = [ pkgs.jq ];
        text = ''
          jq --raw-output '.current | "\(.style) · \(.palette)"' "${state}/look.json"
        '';
      };
    in
    {
      home.packages = [
        (pkgs.writeShellApplication {
          name = "phos-fetch-card";
          runtimeInputs = with pkgs; [
            imagemagick
            jq
            coreutils
            gnused
          ];
          text = builtins.readFile ./fetch-card.sh;
        })
      ];

      programs.fastfetch = {
        enable = true;
        settings = {
          logo = {
            type = "kitty-direct";
            source = "${state}/fetch-card.png";
            width = 26;
            height = 13;
            padding = {
              top = 1;
              left = 1;
              right = 3;
            };
          };
          display = {
            separator = "  ";
            key.width = 11;
            color = {
              keys = "blue";
              separator = "light_black";
            };
            bar = {
              char = {
                elapsed = "━";
                total = "━";
              };
              border = null;
              width = 14;
              color.total = "light_black";
            };
            percent.type = [
              "num"
              "num-color"
              "bar"
            ];
          };
          modules = [
            {
              type = "title";
              color = {
                user = "magenta";
                at = "light_black";
                host = "cyan";
              };
            }
            "break"
            {
              type = "os";
              key = "nixos";
              format = "{version-id} {codename}";
            }
            {
              type = "kernel";
              key = "kernel";
              format = "{release}";
            }
            {
              type = "uptime";
              key = "uptime";
            }
            {
              type = "wm";
              key = "hyprland";
              format = "{version}";
            }
            {
              type = "command";
              key = "look";
              text = "${lookName}/bin/phos-look-name";
            }
            {
              type = "display";
              key = "display";
              compactType = "original-with-refresh-rate";
            }
            {
              type = "cpu";
              key = "cpu";
              format = "{name}";
            }
            {
              type = "gpu";
              key = "gpu";
              format = "{name}";
            }
            {
              type = "memory";
              key = "memory";
              format = "{percentage-bar}  {used} / {total}";
            }
            {
              type = "battery";
              key = "battery";
              format = "{capacity-bar}  {capacity} {status}";
            }
            "break"
            {
              type = "colors";
              symbol = "circle";
              brightness = "normal";
            }
          ];
        };
      };
    };
}
