_: {
  den.aspects.shell.homeManager =
    { pkgs, ... }:
    {
      programs.vesktop = {
        enable = true;
        package = pkgs.vesktop.override {
          vencord = pkgs.vencord.overrideAttrs (previous: {
            preBuild = (previous.preBuild or "") + ''
              mkdir --parents src/userplugins
              cp --recursive ${./vencord} src/userplugins/phosVoice
            '';
          });
        };
        vencord = {
          useSystem = true;
          mutableSettings = true;
          settings.plugins.phosVoice.enabled = true;
        };
      };
    };
}
