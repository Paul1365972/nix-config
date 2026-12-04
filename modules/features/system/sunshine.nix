{ den, ... }:
{
  den.aspects.sunshine = {
    includes = [ den.aspects.hardening ];

    nixos = {
      services.sunshine = {
        enable = true;
        settings = {
          capture = "wlr";
          origin_web_ui_allowed = "pc";
        };
        applications.apps = [ { name = "Desktop"; } ];
      };

      networking.firewall.extraInputRules = ''
        ip saddr { 10.0.0.0/8, 100.64.0.0/10, 172.16.0.0/12, 192.168.0.0/16 } tcp dport { 47984, 47989, 48010 } accept
        ip saddr { 10.0.0.0/8, 100.64.0.0/10, 172.16.0.0/12, 192.168.0.0/16 } udp dport { 47998-48000, 48002, 48010 } accept
        ip6 saddr { fe80::/10, fc00::/7 } tcp dport { 47984, 47989, 48010 } accept
        ip6 saddr { fe80::/10, fc00::/7 } udp dport { 47998-48000, 48002, 48010 } accept
      '';
    };
  };
}
