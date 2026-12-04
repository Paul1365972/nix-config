{ inputs, lib, ... }:
{
  perSystem =
    { system, ... }:
    lib.mkIf (system == "x86_64-linux") {
      packages.installer-iso =
        (inputs.nixpkgs.lib.nixosSystem {
          inherit system;
          modules = [
            "${inputs.nixpkgs}/nixos/modules/installer/cd-dvd/installation-cd-minimal.nix"
            (
              { pkgs, ... }:
              let
                phos = inputs.self.nixosConfigurations.phos.config;
                install-phos = pkgs.writeShellApplication {
                  name = "install-phos";
                  runtimeInputs = with pkgs; [
                    curl
                    efibootmgr
                    gptfdisk
                    parted
                    util-linux
                  ];
                  runtimeEnv = {
                    BOOT_PARTITION = phos.fileSystems."/boot".device;
                    NIXOS_PARTITION = phos.disko.devices.disk.nixos.device;
                    WINDOWS_PARTITION = "/dev/disk/by-partuuid/4108e0ff-da7b-44a0-b78f-192da14180ad";
                    SECRETS_KEY_PATH = "Users/paul/AppData/Local/phos-install/sops-key.txt";
                    FORMAT_AND_MOUNT = lib.getExe phos.system.build.formatMount;
                    FLAKE = "${inputs.self}#phos";
                  };
                  text = builtins.readFile ./install-phos.sh;
                };
              in
              {
                nix.settings = {
                  substituters = lib.mkForce phos.nix.settings.substituters;
                  trusted-public-keys = lib.mkForce phos.nix.settings.trusted-public-keys;
                };

                environment.systemPackages = [
                  pkgs.helix
                  pkgs.sops
                  install-phos
                ];
              }
            )
          ];
        }).config.system.build.isoImage;
    };
}
