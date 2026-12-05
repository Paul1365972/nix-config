{ lib, ... }:
{
  perSystem =
    { pkgs, system, ... }:
    lib.mkIf (system == "x86_64-linux") {
      packages.t3code = pkgs.appimageTools.wrapType2 (finalAttrs: {
        pname = "t3code";
        version = "0.1.13";
        src = pkgs.fetchurl {
          url = "https://github.com/pingdotgg/t3code/releases/download/v${finalAttrs.version}/T3-Code-x86_64.AppImage";
          hash = "sha256-2sG76ek8Gl+wlCMyvvqZhZf2oIYjKod2bvXYI1pE9W0=";
        };

        extraBwrapArgs = [ "--ro-bind-try /etc/ssh /etc/ssh" ];

        nativeBuildInputs = [ pkgs.makeWrapper ];
        extraInstallCommands = ''
          install -Dm644 ${finalAttrs.contents}/t3code.desktop "$out/share/applications/t3code.desktop"
          substituteInPlace "$out/share/applications/t3code.desktop" --replace-fail 'Exec=AppRun' 'Exec=t3code'
          cp -r ${finalAttrs.contents}/usr/share/icons "$out/share/"
          makeWrapper "$out/bin/t3code" "$out/bin/t3" \
            --set ELECTRON_RUN_AS_NODE 1 \
            --add-flags "${finalAttrs.contents}/resources/app.asar/apps/server/dist/bin.mjs"
        '';

        meta = {
          inherit (pkgs.t3code.meta) description homepage license;
          mainProgram = "t3code";
          platforms = [ "x86_64-linux" ];
        };
      });
    };
}
