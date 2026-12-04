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
                  runtimeInputs = [
                    pkgs.efibootmgr
                    pkgs.util-linux
                  ];
                  text = ''
                    boot=${phos.fileSystems."/boot".device}
                    ${lib.getExe phos.system.build.formatMount}
                    mount --mkdir --options umask=0077 "$boot" /mnt/boot
                    mount --mkdir --types ntfs3 --options ro /dev/disk/by-partuuid/4108e0ff-da7b-44a0-b78f-192da14180ad /windows
                    install -D --mode=0600 /windows/Users/paul/AppData/Local/phos-install/sops-key.txt /mnt/var/lib/sops-nix/key.txt
                    umount /windows
                    nixos-install --flake ${inputs.self}#phos --no-root-passwd --no-channel-copy
                    [[ $(efibootmgr) == *"Linux Boot Manager"* ]] ||
                      efibootmgr --create --disk "/dev/$(lsblk --noheadings --output PKNAME "$boot")" --part 1 \
                        --label "Linux Boot Manager" --loader '\EFI\systemd\systemd-bootx64.efi'
                  '';
                };
              in
              {
                environment.systemPackages = [
                  pkgs.helix
                  install-phos
                ];
              }
            )
          ];
        }).config.system.build.isoImage;
    };
}
