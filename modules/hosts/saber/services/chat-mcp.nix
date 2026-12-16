{ inputs, lib, ... }:
let
  listen = "127.0.0.1:8093";
  role = "chat_mcp";
  mediaStore = "/mnt/hdd/matrix-media";
  readableTables = [
    "current_state_events"
    "events"
    "event_json"
    "event_relations"
    "event_search"
    "redactions"
    "local_current_membership"
    "local_media_repository"
    "room_stats_state"
    "room_stats_current"
    "profiles"
  ];
in
{
  den.aspects.saber.provides.chat-mcp.nixos =
    {
      config,
      pkgs,
      utils,
      ...
    }:
    let
      package = inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.chat-mcp;
      synapse = config.services.matrix-synapse.settings;
    in
    {
      users.users.chat-mcp = {
        isSystemUser = true;
        group = "chat-mcp";
      };
      users.groups.chat-mcp = { };

      services.postgresql = {
        ensureUsers = [ { name = role; } ];
        identMap = ''
          saber chat-mcp ${role}
        '';
        authentication = lib.mkAfter ''
          local ${synapse.database.args.database} ${role} peer map=saber
        '';
      };

      systemd.tmpfiles.rules = [ "A+ ${mediaStore} - - - - u:chat-mcp:rX,d:u:chat-mcp:rX" ];
      services.tailscale.serve.services.chat-mcp.endpoints."tcp:443" = "http://${listen}";

      systemd.services.chat-mcp-db-grants = {
        description = "Read-only database access for chat-mcp";
        requires = [ "postgresql.target" ];
        after = [
          "postgresql.target"
          "matrix-synapse.service"
        ];
        serviceConfig = {
          Type = "oneshot";
          RemainAfterExit = true;
          User = "postgres";
        };
        script = ''
          ${lib.getExe' config.services.postgresql.finalPackage "psql"} \
            --set ON_ERROR_STOP=1 --single-transaction --dbname ${synapse.database.args.database} \
            --command 'ALTER ROLE ${role} SET default_transaction_read_only = on' \
            --command "ALTER ROLE ${role} SET statement_timeout = '15s'" \
            --command 'REVOKE ALL ON ALL TABLES IN SCHEMA public FROM ${role}' \
            --command 'GRANT SELECT ON ${lib.concatStringsSep ", " readableTables} TO ${role}'
        '';
      };

      systemd.services.chat-mcp = {
        description = "Read-only MCP server over the bridged chats";
        wantedBy = [ "multi-user.target" ];
        requires = [ "chat-mcp-db-grants.service" ];
        after = [ "chat-mcp-db-grants.service" ];
        unitConfig.RequiresMountsFor = mediaStore;
        serviceConfig = {
          ExecStart = utils.escapeSystemdExecArgs [
            (lib.getExe package)
            "--listen=${listen}"
            "--public-url=https://chat-mcp.echidna-ghost.ts.net"
            "--user=@paul:${synapse.server_name}"
            "--media-store=${mediaStore}"
            "--synapse-database=host=${synapse.database.args.host} dbname=${synapse.database.args.database} user=${role}"
          ];
          User = "chat-mcp";
          Group = "chat-mcp";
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
          RestrictAddressFamilies = [
            "AF_INET"
            "AF_UNIX"
          ];
          RestrictNamespaces = true;
          RestrictRealtime = true;
          RestrictSUIDSGID = true;
          SystemCallArchitectures = "native";
          SystemCallFilter = [
            "@system-service"
            "~@privileged"
            "~@resources"
          ];
          UMask = "0077";
        };
      };
    };
}
