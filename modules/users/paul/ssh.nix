{
  den,
  inputs,
  lib,
  ...
}:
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

  den.aspects.github-identity = { user, ... }: {
    nixos = {
      sops.secrets.id_github = {
        sopsFile = inputs.self + "/secrets/github.yaml";
        owner = user.userName;
        mode = "0400";
      };

      programs.ssh = {
        extraConfig = ''
          Host github.com
            IdentityFile /run/secrets/id_github
        '';
        knownHosts."github.com".publicKey =
          "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOMqqnkVzrm0SdG6UOoqKLsabgH5C9okWi0dh2l9GKJl";
      };
    };

    homeManager.programs.git.signing = {
      format = "ssh";
      key = "/run/secrets/id_github";
      signByDefault = true;
    };
  };

  den.aspects.ssh-identities = { user, ... }: {
    includes = [ den.aspects.github-identity ];

    nixos = {
      sops.secrets =
        lib.genAttrs
          [
            "id_phos"
            "id_opencode"
            "geomesh-hetzner"
          ]
          (_: {
            sopsFile = inputs.self + "/secrets/workstations.yaml";
            owner = user.userName;
            mode = "0400";
          });

      programs.ssh = {
        systemd-ssh-proxy.enable = false;
        extraConfig = ''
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
      };
    };
  };
}
