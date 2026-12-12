{
  den.aspects.saber.nixos = {
    services.tailscale.extraSetFlags = [ "--advertise-exit-node" ];
    services.tailscale.useRoutingFeatures = "server";
  };
}
