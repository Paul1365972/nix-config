{ inputs, lib, ... }:
let
  listen = "127.0.0.1:8094";
  publicHost = "html.paul.moe";
  stateDir = "/var/lib/html-share";
in
{
  den.aspects.saber.provides.html-share.nixos =
    {
      config,
      pkgs,
      utils,
      ...
    }:
    let
      package = inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.html-share;
      inherit (config.services.caddy) group;
    in
    {
      users.users.html-share = {
        isSystemUser = true;
        inherit group;
      };

      services.caddy.virtualHosts."http://${publicHost}".extraConfig = ''
        @upload method PUT
        reverse_proxy @upload http://${listen}
        root * ${stateDir}/sites
        file_server
        encode zstd gzip
        header {
          Cache-Control "no-cache, no-transform"
          X-Robots-Tag noindex
        }
      '';
      services.tailscale.serve.services.html-share.endpoints."tcp:443" = "http://${listen}";

      systemd.services.html-share = {
        description = "Static sites at unguessable links on ${publicHost}";
        wantedBy = [ "multi-user.target" ];
        serviceConfig = {
          ExecStart = utils.escapeSystemdExecArgs [
            (lib.getExe package)
            "--listen=${listen}"
            "--mcp-host=html-share.echidna-ghost.ts.net"
            "--site-url=https://${publicHost}"
            "--state-dir=${stateDir}"
          ];
          User = "html-share";
          Group = group;
          StateDirectory = "html-share";
          StateDirectoryMode = "0750";
          UMask = "0027";
          Restart = "always";

          CapabilityBoundingSet = "";
          IPAddressAllow = "localhost";
          IPAddressDeny = "any";
          LockPersonality = true;
          MemoryDenyWriteExecute = true;
          NoNewPrivileges = true;
          PrivateDevices = true;
          PrivateTmp = true;
          PrivateUsers = true;
          ProcSubset = "pid";
          ProtectClock = true;
          ProtectControlGroups = true;
          ProtectHome = true;
          ProtectHostname = true;
          ProtectKernelLogs = true;
          ProtectKernelModules = true;
          ProtectKernelTunables = true;
          ProtectProc = "invisible";
          ProtectSystem = "strict";
          RestrictAddressFamilies = [ "AF_INET" ];
          RestrictNamespaces = true;
          RestrictRealtime = true;
          RestrictSUIDSGID = true;
          SystemCallArchitectures = "native";
          SystemCallFilter = [
            "@system-service"
            "~@privileged"
            "~@resources"
          ];
        };
      };
    };
}
