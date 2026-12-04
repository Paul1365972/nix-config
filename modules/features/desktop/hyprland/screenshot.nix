_: {
  den.aspects.hyprland-desktop.homeManager =
    { pkgs, ... }:
    {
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
      ];
    };
}
