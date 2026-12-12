{ den, inputs, ... }:
{
  den.aspects.tailscale.nixos.services.tailscale.enable = true;

  den.aspects.tailscale-operator = { user, ... }: {
    nixos.services.tailscale.extraSetFlags = [ "--operator=${user.userName}" ];
  };

  den.aspects.tailscale-ssh = {
    includes = [ den.aspects.tailscale ];
    nixos.services.tailscale.extraSetFlags = [ "--ssh" ];
  };

  den.aspects.tailscale-auth-key = { host, ... }: {
    includes = [ den.aspects.tailscale-ssh ];
    nixos = { config, ... }: {
      services.tailscale.authKeyFile = config.sops.secrets.tailscale-authkey.path;

      sops.secrets.tailscale-authkey.sopsFile = inputs.self + "/secrets/${host.name}.yaml";
    };
  };
}
