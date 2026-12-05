{ den, inputs, ... }:
{
  den.aspects.tailscale.nixos.services.tailscale.enable = true;

  den.aspects.tailscale-operator = { user, ... }: {
    nixos.services.tailscale.extraSetFlags = [ "--operator=${user.userName}" ];
  };

  den.aspects.tailscale-auth-key = { host, ... }: {
    includes = [ den.aspects.tailscale ];
    nixos = { config, ... }: {
      services.tailscale = {
        authKeyFile = config.sops.secrets.tailscale-authkey.path;
        extraSetFlags = [ "--ssh" ];
      };

      sops.secrets.tailscale-authkey.sopsFile = inputs.self + "/secrets/${host.name}.yaml";
    };
  };
}
