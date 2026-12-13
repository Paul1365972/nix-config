{ den, lib, ... }:
let
  dpms = action: ''hyprctl dispatch "hl.dsp.dpms({ action = '${action}' })"'';
  regionalFormats = lib.genAttrs [
    "LC_ADDRESS"
    "LC_MEASUREMENT"
    "LC_MONETARY"
    "LC_NAME"
    "LC_NUMERIC"
    "LC_PAPER"
    "LC_TELEPHONE"
    "LC_TIME"
  ] (_: "de_DE.UTF-8");
in
{
  den.aspects.hyprland-desktop = {
    includes = with den.aspects; [
      audio
      bluetooth
      theme
      shell
      fetch
    ];

    nixos =
      { pkgs, ... }:
      {
        programs.hyprland = {
          enable = true;
          withUWSM = true;
          # Hyprland 0.57 tiles windows below the minimum size their app declares and crops what the app still draws; upstream has no fix yet.
          package = pkgs.hyprland.overrideAttrs (previous: {
            patches = previous.patches or [ ] ++ [ ./hyprland-tiles-respect-minimum-sizes.patch ];
          });
          # Backported from xdph main: 1.5.0 leaves a share frozen when its output or window goes away; drop with the next release.
          portalPackage = pkgs.xdg-desktop-portal-hyprland.overrideAttrs (previous: {
            patches = previous.patches or [ ] ++ [ ./xdph-end-shares-with-their-source.patch ];
          });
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

        i18n.extraLocaleSettings = regionalFormats;

        xdg.portal.config.hyprland = {
          default = [
            "hyprland"
            "gtk"
          ];
          "org.freedesktop.impl.portal.Settings" = [ "gtk" ];
          "org.freedesktop.impl.portal.FileChooser" = [ "gtk" ];
          "org.freedesktop.impl.portal.Secret" = [ "gnome-keyring" ];
        };

        environment.sessionVariables = {
          NIXOS_OZONE_WL = "1";
          ELECTRON_OZONE_PLATFORM_HINT = "auto";
        };
      };

    homeManager = {
      systemd.user.sessionVariables = regionalFormats;

      wayland.windowManager.hyprland = {
        enable = true;
        package = null;
        portalPackage = null;
        systemd.enable = false;
        settings.monitor = [
          {
            output = "eDP-1";
            mode = "highrr";
            scale = 1.333333;
          }
          {
            output = "";
            mode = "highrr";
            scale = 1.25;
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
            after_sleep_cmd = "${dpms "on"}; qs -c phos ipc call shell resume";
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
    };
  };
}
