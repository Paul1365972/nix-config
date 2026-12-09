_: {
  den.aspects.shell.homeManager =
    { pkgs, ... }:
    {
      programs.vesktop = {
        enable = true;
        package = pkgs.vesktop.override {
          # Discord breaks older Vencord builds and nixpkgs lags behind; drop this once nixpkgs ships the version.
          vencord = pkgs.vencord.overrideAttrs (previous: {
            version = "1.15.22";
            src = previous.src.override { hash = "sha256-cpMJLNVFCONAGSRxY7Mq5SLnvzD0pLl4GzqRwunR/ek="; };
            preBuild = (previous.preBuild or "") + ''
              mkdir --parents src/userplugins
              cp --recursive ${./vencord} src/userplugins/phosVoice
            '';
          });
        };
        mutableSettings = true;
        # Tiles on the 1600 px wide laptop panel are narrower than Vesktop's 940 px minimum, which Chromium keeps and Hyprland clips.
        settings.disableMinSize = true;
        vencord = {
          useSystem = true;
          mutableSettings = true;
          settings.plugins.phosVoice.enabled = true;
        };
      };
    };
}
