{ inputs, ... }:
{
  perSystem =
    { config, pkgs, ... }:
    {
      packages.provision-zerotwo = pkgs.writeShellApplication {
        name = "provision-zerotwo";
        runtimeInputs = [
          config.packages.host-key
          pkgs.nixos-anywhere
          pkgs.openssh
        ];
        text = ''
          target="''${1:-root@zerotwo}"
          [ "$#" -gt 0 ] && shift
          tmp=$(mktemp -d)
          trap 'rm -rf "$tmp"' EXIT

          install -d -m 0700 "$tmp/var/lib/sops-nix" "$tmp/var/lib/tailscale"
          host-key zerotwo | install -m 0600 /dev/stdin "$tmp/var/lib/sops-nix/key.txt"
          ssh "$target" cat /var/lib/tailscale/tailscaled.state |
            install -m 0600 /dev/stdin "$tmp/var/lib/tailscale/tailscaled.state"

          nixos-anywhere \
            --flake ${inputs.self}#zerotwo \
            --target-host "$target" \
            --extra-files "$tmp" \
            "$@"
        '';
      };
    };
}
