_: {
  den.aspects.saber.provides.matrix-bridges = {
    nixos =
      {
        config,
        lib,
        pkgs,
        ...
      }:
      let
        serverName = config.services.matrix-synapse.settings.server_name;
        doublePuppetDir = "/var/lib/matrix-double-puppet";
        doublePuppeted = [
          "matrix-synapse.service"
          "mautrix-signal.service"
          "mautrix-whatsapp.service"
        ];
        doublePuppetRegistration = (pkgs.formats.yaml { }).generate "doublepuppet-registration.yaml" {
          id = "doublepuppet";
          url = null;
          as_token = "$AS_TOKEN";
          hs_token = "unused";
          sender_localpart = "doublepuppet";
          rate_limited = false;
          namespaces.users = [
            {
              regex = "@.*:${lib.escapeRegex serverName}";
              exclusive = false;
            }
          ];
        };
        doublePuppetSecrets = pkgs.writeText "double-puppet-secrets.env" ''
          MAUTRIX_SIGNAL_BRIDGE_LOGIN_SHARED_SECRET=as_token:$AS_TOKEN
          MAUTRIX_WHATSAPP_BRIDGE_LOGIN_SHARED_SECRET=as_token:$AS_TOKEN
        '';
        bridgeSettings = database: network: {
          homeserver.address = "http://127.0.0.1:8008";
          database = {
            type = "postgres";
            uri = "postgresql:///${database}?host=/run/postgresql&user=${database}";
          };
          bridge = {
            permissions = {
              ${serverName} = "user";
              "@paul:${serverName}" = "admin";
            };
            private_chat_portal_meta = true;
          };
          matrix.federate_rooms = false;
          backfill = {
            enabled = true;
            max_initial_messages = 100000;
            max_catchup_messages = 10000;
            threads.max_initial_messages = 500;
          };
          network = network // {
            # chat-mcp reads and searches polls as the text messages this produces.
            extev_polls = false;
          };
        };
      in
      {
        services.postgresql = {
          ensureDatabases = [
            "mautrixsignal"
            "mautrixwhatsapp"
          ];
          ensureUsers = [
            {
              name = "mautrixsignal";
              ensureDBOwnership = true;
            }
            {
              name = "mautrixwhatsapp";
              ensureDBOwnership = true;
            }
          ];
          identMap = ''
            saber mautrix-signal    mautrixsignal
            saber mautrix-whatsapp  mautrixwhatsapp
          '';
          authentication = lib.mkAfter ''
            local mautrixsignal     mautrixsignal     peer map=saber
            local mautrixwhatsapp   mautrixwhatsapp   peer map=saber
          '';
        };

        # Double puppeting joins the user to every portal and sends their own messages as them.
        systemd.services.matrix-double-puppet = {
          description = "Appservice token that lets the bridges act as the user they bridge";
          requiredBy = doublePuppeted;
          before = doublePuppeted;
          path = [
            pkgs.envsubst
            pkgs.openssl
          ];
          serviceConfig = {
            Type = "oneshot";
            RemainAfterExit = true;
            StateDirectory = baseNameOf doublePuppetDir;
            WorkingDirectory = doublePuppetDir;
            Group = "matrix-synapse";
            UMask = "0027";
          };
          script = ''
            if [ ! -e registration.yaml ]; then
              export AS_TOKEN=$(openssl rand -hex 32)
              envsubst -i ${doublePuppetSecrets} -o bridges.env
              envsubst -i ${doublePuppetRegistration} -o registration.yaml.new
              mv registration.yaml.new registration.yaml
            fi
          '';
        };
        services.matrix-synapse.settings.app_service_config_files = [
          "${doublePuppetDir}/registration.yaml"
        ];

        services.mautrix-signal = {
          package = pkgs.mautrix-signal.override { withGoolm = true; };
          enable = true;
          registerToSynapse = true;
          environmentFile = "${doublePuppetDir}/bridges.env";
          settings = bridgeSettings "mautrixsignal" {
            displayname_template = ''{{or .ContactName .Nickname .ProfileName .PhoneNumber "Unknown user"}}'';
          };
        };

        services.mautrix-whatsapp = {
          package = pkgs.mautrix-whatsapp.override { withGoolm = true; };
          enable = true;
          registerToSynapse = true;
          environmentFile = "${doublePuppetDir}/bridges.env";
          settings = bridgeSettings "mautrixwhatsapp" {
            displayname_template = ''{{or .FullName .BusinessName .PushName .Phone "Unknown user"}} (WA)'';
            history_sync = {
              request_full_sync = true;
              dispatch_wait = "2m";
              full_sync_config = {
                days_limit = 1095;
                size_mb_limit = 2048;
                storage_quota_mb = 10240;
              };
              media_requests.max_async_handle = 4;
            };
          };
        };
      };
  };
}
