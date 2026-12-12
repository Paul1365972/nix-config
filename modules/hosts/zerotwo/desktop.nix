_: {
  den.aspects.zerotwo.provides.desktop = {
    user.linger = true;

    nixos =
      { pkgs, ... }:
      let
        # nixpkgs carries 1.2.0, whose screen capture never completes against wayvnc.
        vncdotool = pkgs.python3Packages.vncdotool.overridePythonAttrs (
          finalAttrs: _: {
            version = "2.0.0";
            src = pkgs.fetchFromGitHub {
              owner = "sibson";
              repo = "vncdotool";
              tag = "v${finalAttrs.version}";
              hash = "sha256-wG6yVYyA1c8RJnNdzLM6DkJ9rrn5cPg17NT28iVuTY8=";
            };
            nativeBuildInputs = [ ];
            propagatedBuildInputs = [ ];
            build-system = [ pkgs.python3Packages.hatchling ];
            dependencies =
              with pkgs.python3Packages;
              [
                autobahn
                cryptography
                pillow
                twisted
              ]
              ++ twisted.optional-dependencies.tls;
            doCheck = false;
          }
        );
      in
      {
        programs.labwc.enable = true;

        environment.systemPackages = [
          vncdotool
          pkgs.chromium
          pkgs.foot
        ];

        fonts.packages = with pkgs; [
          noto-fonts
          noto-fonts-cjk-sans
          noto-fonts-color-emoji
        ];
      };

    homeManager =
      { lib, pkgs, ... }:
      {
        wayland.windowManager.labwc.enable = true;

        systemd.user.services.labwc = {
          Unit.Description = "Desktop without a monitor, for agents to drive";
          Service = {
            Environment = [
              "WLR_BACKENDS=headless"
              "WLR_RENDER_DRM_DEVICE=/dev/dri/by-path/pci-0000:00:02.0-render"
            ];
            ExecStart = lib.getExe pkgs.labwc;
            Restart = "always";
          };
          Install.WantedBy = [ "default.target" ];
        };

        services.wayvnc = {
          enable = true;
          autoStart = true;
          settings = {
            address = "127.0.0.1";
            port = 5900;
          };
        };
      };
  };
}
