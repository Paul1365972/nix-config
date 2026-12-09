{ inputs, ... }:
{
  perSystem =
    { config, pkgs, ... }:
    let
      image = inputs.self.nixosConfigurations.darkness.config.system.build.sdImage;
    in
    {
      packages.darkness-sd-image = image;

      packages.provision-darkness = pkgs.writeShellApplication {
        name = "provision-darkness";
        runtimeInputs = with pkgs; [
          config.packages.host-key
          jq
          util-linux
          zstd
        ];
        text = ''
          out="''${1:-result-darkness.img}"
          zstd -d -f ${image}/sd-image/*.img.zst -o "$out"
          chmod 600 "$out"
          read -r offset length < <(sfdisk -J "$out" | jq -r '.partitiontable.partitions[1] | "\(.start * 512) \(.size * 512)"')
          mount_point=$(mktemp -d)
          trap 'rmdir "$mount_point"' EXIT
          sudo mount -o "loop,offset=$offset,sizelimit=$length" "$out" "$mount_point"
          trap 'sudo umount "$mount_point"; rmdir "$mount_point"' EXIT
          sudo install -d -m 0700 "$mount_point/var/lib/sops-nix"
          host-key darkness | sudo install -m 0600 /dev/stdin "$mount_point/var/lib/sops-nix/key.txt"
          echo "-> $out"
        '';
      };
    };
}
