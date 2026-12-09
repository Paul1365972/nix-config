_: {
  den.aspects.hyprland-desktop.homeManager =
    { osConfig, pkgs, ... }:
    let
      hyprland = osConfig.programs.hyprland.package;
      capture-region = pkgs.writeShellApplication {
        name = "capture-region";
        runtimeInputs = with pkgs; [
          hyprland
          wayfreeze
          slurp
          grim
          jq
        ];
        text = ''
          exec {frozen}< <(exec wayfreeze --hide-cursor --after-freeze-cmd echo)
          freezer=$!
          trap 'kill "$freezer" 2>/dev/null || true' EXIT
          trap 'exit 1' INT TERM HUP
          read -r -t 5 -u "$frozen" || exit 1

          windows=$({ hyprctl -j monitors; hyprctl -j clients; } | jq --raw-output --slurp '
            (.[0] | map(.activeWorkspace.name, .specialWorkspace.name)) as $visible
            | .[1][]
            | select(.mapped and (.hidden | not) and (.pinned or (.workspace.name | IN($visible[]))))
            | "\(.at[0]),\(.at[1]) \(.size[0])x\(.size[1])"
          ')
          if [[ -n $windows ]]; then
            region=$(slurp -d <<< "$windows") || exit 1
          else
            region=$(slurp -d) || exit 1
          fi
          grim -g "$region" "$@"
        '';
      };
    in
    {
      home.packages = [
        pkgs.hyprpicker
        (pkgs.writeShellApplication {
          name = "screenshot";
          runtimeInputs = with pkgs; [
            capture-region
            hyprland
            grim
            jq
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
              screen) grim -o "$(hyprctl -j monitors | jq --raw-output '.[] | select(.focused).name')" "$file" ;;
              region) capture-region "$file" || exit 0 ;;
              annotate)
                capture=$(mktemp --tmpdir screenshot-XXXXXX.png)
                trap 'rm -f -- "$capture"' EXIT
                capture-region "$capture" || exit 0
                satty --filename "$capture" --output-filename "$file" --copy-command wl-copy --early-exit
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
            capture-region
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
            text=$(capture-region -s 3 - | tesseract - - --psm 6 -l deu+eng+jpn -c preserve_interword_spaces=1 2>/dev/null) || exit 0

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
}
