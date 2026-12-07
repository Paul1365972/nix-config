{ den, ... }:
let
  dpms = action: ''hyprctl dispatch "hl.dsp.dpms({ action = '${action}' })"'';
in
{
  den.aspects.hyprland-desktop = {
    includes = with den.aspects; [
      audio
      bluetooth
      theme
      shell
    ];

    nixos =
      { lib, pkgs, ... }:
      {
        programs.hyprland = {
          enable = true;
          withUWSM = true;
        };

        i18n.inputMethod = {
          enable = true;
          type = "fcitx5";
          fcitx5 = {
            waylandFrontend = true;
            addons = [ pkgs.fcitx5-mozc ];
            settings.globalOptions.Behavior.ShareInputState = "All";
            settings.inputMethod = {
              "Groups/0" = {
                Name = "Default";
                "Default Layout" = "us";
                DefaultIM = "keyboard-us";
              };
              "Groups/0/Items/0".Name = "keyboard-us";
              "Groups/0/Items/1".Name = "mozc";
              GroupOrder."0" = "Default";
            };
          };
        };

        i18n.extraLocaleSettings = lib.genAttrs [
          "LC_ADDRESS"
          "LC_MEASUREMENT"
          "LC_MONETARY"
          "LC_NAME"
          "LC_NUMERIC"
          "LC_PAPER"
          "LC_TELEPHONE"
          "LC_TIME"
        ] (_: "de_DE.UTF-8");

        environment.sessionVariables.NIXOS_OZONE_WL = "1";
      };

    homeManager =
      { pkgs, ... }:
      {
        wayland.windowManager.hyprland = {
          enable = true;
          package = null;
          portalPackage = null;
          systemd.enable = false;
          settings.monitor = [
            {
              output = "eDP-1";
              mode = "highrr";
              scale = 1.6;
            }
            {
              output = "";
              mode = "highrr";
              bitdepth = 10;
            }
          ];
          extraConfig = builtins.readFile ./hyprland.lua;
        };

        xdg.configFile."hypr/keybinds.lua".source = ./keybinds.lua;

        programs.kitty = {
          enable = true;
          font = {
            name = "JetBrainsMono Nerd Font";
            size = 11;
          };
          settings = {
            window_padding_width = 10;
            confirm_os_window_close = 0;
            enable_audio_bell = false;
            cursor_trail = 3;
            tab_bar_style = "powerline";
          };
          keybindings = {
            "ctrl+c" = "copy_or_interrupt";
            "ctrl+v" = "paste_from_clipboard";
            "alt+shift+d" = "launch --cwd=current";
          };
          # The shell writes this file whenever the theme changes.
          extraConfig = "include phos-theme.conf";
        };

        services.cliphist.enable = true;

        services.hypridle = {
          enable = true;
          settings = {
            general = {
              lock_cmd = "qs -c phos ipc call lock lock";
              inhibit_sleep = 3;
              before_sleep_cmd = "loginctl lock-session";
              after_sleep_cmd = dpms "on";
            };
            listener = [
              {
                timeout = 300;
                on-timeout = "loginctl lock-session";
              }
              {
                timeout = 330;
                on-timeout = dpms "off";
                on-resume = dpms "on";
              }
              {
                timeout = 1800;
                on-timeout = "systemd-ac-power || systemctl suspend";
              }
            ];
          };
        };

        home.packages = [
          pkgs.hyprpicker
          (pkgs.writeShellApplication {
            name = "screenshot";
            runtimeInputs = with pkgs; [
              grim
              slurp
              satty
              wl-clipboard
              libnotify
              coreutils
            ];
            text = ''
              directory="''${XDG_PICTURES_DIR:-$HOME/Pictures}/Screenshots"
              mkdir --parents "$directory"
              file="$directory/$(date +%Y-%m-%d_%H-%M-%S).png"

              case "''${1:-region}" in
                screen) grim "$file" ;;
                region) grim -g "$(slurp -d)" "$file" ;;
                annotate)
                  grim -g "$(slurp -d)" - | satty --filename - --output-filename "$file" --copy-command wl-copy --early-exit
                  exit 0
                  ;;
                *) echo "usage: screenshot [region|screen|annotate]" >&2; exit 1 ;;
              esac

              wl-copy --type image/png < "$file"
              notify-send --app-name Screenshot --icon "$file" "Screenshot copied" "Saved to $file"
            '';
          })
          (pkgs.writeShellApplication {
            name = "recognize-text";
            runtimeInputs = with pkgs; [
              grim
              slurp
              wl-clipboard
              libnotify
              coreutils
              (tesseract.override {
                enableLanguages = [
                  "deu"
                  "eng"
                  "jpn"
                ];
              })
            ];
            text = ''
              region=$(slurp -d) || exit 0
              text=$(grim -s 3 -g "$region" - | tesseract - - --psm 6 -l deu+eng+jpn -c preserve_interword_spaces=1 2>/dev/null)

              if [[ -z ''${text//[[:space:]]/} ]]; then
                notify-send --app-name "Text recognition" --icon edit-find "No text found" "Nothing readable in that region."
                exit 0
              fi

              printf '%s' "$text" | wl-copy
              preview=$(printf '%s' "$text" | head --lines 4 | cut --characters -100)
              preview=''${preview//&/\&amp;}
              notify-send --app-name "Text recognition" --icon edit-paste "Text copied" "''${preview//</\&lt;}"
            '';
          })
        ];
      };
  };
}
