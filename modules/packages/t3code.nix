{ lib, ... }:
{
  perSystem =
    { pkgs, system, ... }:
    lib.mkIf (system == "x86_64-linux") {
      packages.t3code = pkgs.stdenvNoCC.mkDerivation (
        finalAttrs:
        let
          runtimeLibs = with pkgs; [
            libGL
            libappindicator-gtk3
            libnotify
            libpulseaudio
            libsecret
            pipewire
            vulkan-loader
            wayland
          ];
        in
        {
          pname = "t3code";
          version = "0.1.15";
          src = pkgs.appimageTools.extract {
            inherit (finalAttrs) pname version;
            src = pkgs.fetchurl {
              url = "https://github.com/pingdotgg/t3code/releases/download/v${finalAttrs.version}/T3-Code-x86_64.AppImage";
              hash = "sha256-rgdPSRFqAxLxQnS77RQONukf0ftNP/aHlZcP6cJzM6k=";
            };
          };

          dontUnpack = true;
          dontStrip = true;
          nativeBuildInputs = [
            pkgs.autoPatchelfHook
            pkgs.makeWrapper
          ];
          buildInputs = [
            pkgs.gtk3
            pkgs.stdenv.cc.cc.lib
          ]
          ++ runtimeLibs
          ++ pkgs.appimageTools.defaultFhsEnvArgs.multiPkgs pkgs;
          appendRunpaths = [ (lib.makeLibraryPath runtimeLibs) ];
          autoPatchelfIgnoreMissingDeps = [ "libc.musl-x86_64.so.1" ];

          installPhase = ''
            runHook preInstall

            mkdir -p "$out/libexec/t3code" "$out/share"
            cp -r "$src"/. "$out/libexec/t3code/"
            chmod -R u+w "$out/libexec/t3code"
            rm -rf "$out/libexec/t3code/"{AppRun,.DirIcon,t3code.png,t3code.desktop,usr}
            ln -sf "${pkgs.vulkan-loader}/lib/libvulkan.so.1" "$out/libexec/t3code/libvulkan.so.1"

            install -Dm644 "$src/t3code.desktop" "$out/share/applications/t3code.desktop"
            substituteInPlace "$out/share/applications/t3code.desktop" --replace-fail 'Exec=AppRun' 'Exec=t3code'
            cp -r "$src/usr/share/icons" "$out/share/"

            makeWrapper "$out/libexec/t3code/t3code" "$out/bin/t3code" \
              --prefix XDG_DATA_DIRS : "${pkgs.gtk3}/share/gsettings-schemas/${pkgs.gtk3.name}"
            makeWrapper "$out/libexec/t3code/t3code" "$out/bin/t3" \
              --set ELECTRON_RUN_AS_NODE 1 \
              --add-flags "$out/libexec/t3code/resources/app.asar/apps/server/dist/bin.mjs"

            runHook postInstall
          '';

          meta = pkgs.t3code.meta // {
            mainProgram = "t3code";
          };
        }
      );
    };
}
