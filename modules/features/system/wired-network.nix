{
  den.aspects.wired-network.nixos = {
    networking.useNetworkd = true;
    networking.useDHCP = false;
    systemd.network.networks."10-lan" = {
      matchConfig.Type = "ether";
      networkConfig.DHCP = "yes";
    };
    networking.firewall.enable = true;
  };
}
