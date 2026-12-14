{ den, inputs, ... }:
{
  flake-file.inputs.comin = {
    url = "github:nlewo/comin";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  den.aspects.comin.nixos = {
    imports = [ inputs.comin.nixosModules.comin ];

    services.comin = {
      enable = true;
      remotes = [
        {
          name = "origin";
          url = "https://github.com/Paul1365972/nix-config.git";
          branches.main.name = "main";
        }
      ];
    };
  };

  # WSL and Lanzaboote read only the default system profile, while comin writes to its own.
  den.aspects.comin-system-profile = {
    includes = [ den.aspects.comin ];

    nixos =
      {
        config,
        lib,
        pkgs,
        ...
      }:
      let
        installSystemGeneration =
          installBootLoader:
          lib.getExe (
            pkgs.writeShellApplication {
              name = "install-system-generation";
              runtimeInputs = [ config.nix.package ];
              text = ''
                nix-env --profile /nix/var/nix/profiles/system --set "$1"
                exec ${installBootLoader} "$1"
              '';
            }
          );
      in
      {
        options.system.build.installBootLoader = lib.mkOption {
          apply = if config.services.comin.enable then installSystemGeneration else lib.id;
        };
      };
  };
}
