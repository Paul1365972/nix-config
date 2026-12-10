{ inputs, ... }:
{
  den.aspects.mutable-settings.nixos =
    { lib, ... }:
    {
      # Home Manager's mkImpureConfigMerger keeps settings removed from Nix (nix-community/home-manager#10021).
      home-manager.extraSpecialArgs.lib =
        (import "${inputs.home-manager}/modules/lib/stdlib-extended.nix" lib).extend
          (
            _: previous: {
              hm = previous.hm // {
                generators = previous.hm.generators // {
                  mkImpureConfigMerger =
                    arguments@{
                      pkgs,
                      format,
                      path,
                      staticSettings,
                      ...
                    }:
                    let
                      reader = arguments.reader or null;
                      declaration = builtins.toJSON {
                        inherit path format;
                        settings = "${staticSettings}";
                        reader =
                          if reader == null then
                            null
                          else
                            "${pkgs.writeShellScript "mutable-settings-reader" ''exec ${reader} "$1"''}";
                      };
                    in
                    ''
                      hmMutableSettingsDeclarations+=(${lib.escapeShellArg declaration})
                    ''
                    + previous.hm.generators.mkImpureConfigMerger arguments;
                };
              };
            }
          );

      home-manager.sharedModules = [
        (
          {
            config,
            lib,
            pkgs,
            ...
          }:
          let
            prune-removed-settings = pkgs.writeShellApplication {
              name = "prune-removed-settings";
              runtimeInputs = [
                pkgs.coreutils
                pkgs.diffutils
                pkgs.jaq
              ];
              runtimeEnv = {
                store_directory = builtins.storeDir;
                removed_settings_library = pkgs.writeTextDir "removed-settings.jq" (
                  builtins.readFile ./removed-settings.jq
                );
              };
              # The single-quoted strings are jaq filters, whose variables must not expand.
              excludeShellChecks = [ "SC2016" ];
              text = builtins.readFile ./prune-removed-settings.sh;
            };
          in
          {
            home.activation.pruneRemovedSettings =
              lib.hm.dag.entryAfter
                (lib.attrNames (removeAttrs config.home.activation [ "pruneRemovedSettings" ]))
                ''
                  ${lib.getExe prune-removed-settings} ''${DRY_RUN:+--dry-run} ''${VERBOSE:+--verbose} \
                    "$hmStatePath/mutable-settings.json" \
                    ''${hmMutableSettingsDeclarations[@]+"''${hmMutableSettingsDeclarations[@]}"}
                '';
          }
        )
      ];
    };
}
