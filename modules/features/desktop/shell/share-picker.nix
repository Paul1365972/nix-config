_: {
  den.aspects.shell.homeManager =
    { lib, pkgs, ... }:
    let
      sharePicker = pkgs.writers.writePython3Bin "phos-share-picker" { } ''
        import json
        import os
        import socket
        import sys

        path = os.path.join(
            os.environ["XDG_RUNTIME_DIR"], "phos-share-picker.sock"
        )
        request = {
            "outputs": os.environ.get("XDPH_OUTPUT_SHARING_LIST", ""),
            "windows": os.environ.get("XDPH_WINDOW_SHARING_LIST", ""),
            "remember": "--allow-token" in sys.argv[1:],
        }

        shell = socket.socket(socket.AF_UNIX, socket.SOCK_STREAM)
        try:
            shell.connect(path)
        except OSError as error:
            sys.exit(f"The phos shell is not listening at {path}: {error}")

        shell.sendall(json.dumps(request).encode() + b"\n")
        with shell.makefile("rb") as answer:
            sys.stdout.buffer.write(answer.read())
      '';
    in
    {
      # Chromium previews a source and then starts the stream from it; the token lets the second request skip the picker.
      xdg.configFile."hypr/xdph.conf".text = ''
        screencopy {
          allow_token_by_default = true
          custom_picker_binary = ${lib.getExe sharePicker}
        }
      '';
    };
}
