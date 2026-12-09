_: {
  den.aspects.shell.homeManager =
    { pkgs, ... }:
    {
      programs.vesktop = {
        enable = true;
        package = pkgs.vesktop.override {
          # Discord breaks older Vencord builds and nixpkgs lags behind; drop this once nixpkgs ships the version.
          vencord = pkgs.vencord.overrideAttrs (
            finalAttrs: previous: {
              version = "1.15.22";
              src = previous.src.override { hash = "sha256-cpMJLNVFCONAGSRxY7Mq5SLnvzD0pLl4GzqRwunR/ek="; };
              patches = [ ];
              postPatch = "";
              pnpmDeps = pkgs.fetchPnpmDeps {
                inherit (finalAttrs) pname src;
                pnpm = pkgs.pnpm_12;
                fetcherVersion = 5;
                hash = "sha256-/cnY+wj2/oHohUwf7zUHsE4aWI8YdhBNO8jSVuvQH+M=";
              };
              nativeBuildInputs = with pkgs; [
                git
                nodejs
                pnpmConfigHook
                pnpm_12
              ];
              preBuild = (previous.preBuild or "") + ''
                mkdir --parents src/userplugins
                cp --recursive ${./vencord} src/userplugins/phosVoice
              '';
            }
          );
        };
        vencord = {
          useSystem = true;
          mutableSettings = true;
          settings.plugins.phosVoice.enabled = true;
        };
      };
    };
}
