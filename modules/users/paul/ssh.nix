{ inputs, lib, ... }:
let
  publicKeys = (builtins.fromTOML (builtins.readFile (inputs.self + "/secrets/public.toml"))).ssh;
in
{
  den.aspects.ssh =
    { user, ... }:
    let
      keys = publicKeys.${user.name};
    in
    {
      user.openssh.authorizedKeys.keys = [ keys.phos ];

      homeManager.home.file = lib.mapAttrs' (
        name: key: lib.nameValuePair ".ssh/${name}.pub" { text = "${key}\n"; }
      ) keys;
    };

  den.aspects.ssh-identities = { user, ... }: {
    nixos = {
      sops.secrets =
        lib.genAttrs
          [
            "id_phos"
            "id_github"
            "id_opencode"
            "geomesh-hetzner"
          ]
          (_: {
            sopsFile = inputs.self + "/secrets/workstations.yaml";
            owner = user.userName;
            mode = "0400";
          });

      # In the T3 Code sandbox store files show up as owned by nobody, which ssh rejects for ~/.ssh/config and included files but not for the system config itself.
      programs.ssh = {
        systemd-ssh-proxy.enable = false;
        extraConfig = ''
          Host github.com
            IdentityFile /run/secrets/id_github

          Host gitlab.opencode.de
            IdentityFile /run/secrets/id_opencode
            IdentitiesOnly yes

          Host geomesh-hetzner 178.105.137.230
            HostName 178.105.137.230
            IdentityFile /run/secrets/geomesh-hetzner
            User root

          Host *
            IdentityFile /run/secrets/id_phos
        '';
        knownHosts."github.com".publicKey =
          "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOMqqnkVzrm0SdG6UOoqKLsabgH5C9okWi0dh2l9GKJl";
      };
    };

    homeManager = {
      programs.git = {
        signing = {
          format = "ssh";
          key = "/run/secrets/id_github";
          signByDefault = true;
        };
        settings.init.defaultBranch = "main";
      };
    };
  };
}
