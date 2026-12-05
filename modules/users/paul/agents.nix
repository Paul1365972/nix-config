_: {
  den.aspects.agents.homeManager =
    { pkgs, ... }:
    {
      home.packages = with pkgs; [
        bun
        uv
      ];

      programs.claude-code = {
        enable = true;
        context = ./AGENTS.md;
        skills = ./skills;
        mutableSettings = true;
        settings = {
          theme = "dark";
          tui = "fullscreen";
          effortLevel = "high";
          modelSettings = {
            claude-opus-5-5 = {
              effortLevel = "medium";
              autoCompactWindow = 1000000;
            };
            claude-fable-5-1.autoCompactWindow = 1000000;
            claude-fable-5-2.autoCompactWindow = 1000000;
            claude-sonnet-5-5.autoCompactWindow = 1000000;
            claude-haiku-5-5.autoCompactWindow = 1000000;
          };
          cleanupPeriodDays = 36500;
          autoMemoryEnabled = false;
          syncClaudeAiSkills = false;
          showThinkingSummaries = true;
          idleCompaction = false;
          switchModelsOnFlag = false;
          remoteControlAtStartup = false;
          agentPushNotifEnabled = true;
          useAutoModeDuringPlan = true;
          skipAutoPermissionPrompt = true;
          skipDangerousModePermissionPrompt = true;
          skipWorkflowUsageWarning = true;
          worktree.baseRef = "fresh";
          attribution = {
            commit = "";
            pr = "";
            sessionUrl = false;
          };
          enabledPlugins."frontend-design@claude-plugins-official" = true;
          permissions = {
            defaultMode = "auto";
            deny = [
              "mcp__claude_ai_Claude_Docs"
              "mcp__protonmail__send_email"
              "mcp__protonmail__forward_email"
              "mcp__protonmail__delete_emails"
              "mcp__fastmail__send_email"
              "mcp__fastmail__delete_email"
              "mcp__fastmail__upload_attachment"
              "mcp__fastmail__add_to_note"
              "mcp__fastmail__create_note"
              "mcp__fastmail__update_note"
              "mcp__fastmail__delete_note"
              "mcp__fastmail__create_contact"
              "mcp__fastmail__update_contact"
              "mcp__fastmail__delete_contact"
              "mcp__fastmail__create_event"
              "mcp__fastmail__compose_event"
              "mcp__fastmail__update_event"
              "mcp__fastmail__delete_event"
              "mcp__fastmail__rsvp_event"
            ];
          };
          deniedMcpServers = [
            { serverUrl = "https://*mcp.googleapis.com/*"; }
            { serverUrl = "https://mcp.gamma.app/*"; }
          ];
        };
      };

      programs.codex = {
        enable = true;
        context = ./AGENTS.md;
        skills = ./skills;
        mutableSettings = true;
        settings = {
          model = "gpt-6.1-sol";
          model_reasoning_effort = "high";
          approval_policy = "on-request";
          approvals_reviewer = "auto_review";
          sandbox_mode = "workspace-write";
          service_tier = "default";
          history = {
            persistence = "save-all";
            max_bytes = 1099511627776;
          };
          features = {
            workspace_dependencies = false;
            memories = false;
            chronicle = false;
            js_repl = false;
          };
          agents.max_concurrent_threads_per_session = 16;
          memories = {
            generate_memories = false;
            use_memories = false;
            disable_on_external_context = true;
          };
          mcp_servers.fastmail = {
            url = "https://api.fastmail.com/mcp";
            required = false;
            enabled_tools = [
              "search_email"
              "read_email"
              "read_thread"
              "read_attachment"
              "list_folders"
              "list_identities"
            ];
          };
        };
      };

      programs.antigravity-cli = {
        enable = true;
        # T3 Code drives agy through `agy acp`, which the pinned nixpkgs version predates.
        package = pkgs.antigravity-cli.overrideAttrs {
          version = "1.5.25";
          src = pkgs.fetchurl {
            url = "https://storage.googleapis.com/antigravity-public/antigravity-cli/1.5.25-4542227695927296/linux-x64/cli_linux_x64.tar.gz";
            hash = "sha256-G0YCi1ecnhTd/zUsql2SGk6ca9gc36k2q0xI7FwhchA=";
          };
        };
        context.AGENTS = ./AGENTS.md;
      };

      # agy ignores a skill whose folder or SKILL.md is a symlink, which is what `programs.antigravity-cli.skills` creates; a symlink to the whole skills folder works.
      home.file.".gemini/config/skills".source = ./skills;
    };
}
