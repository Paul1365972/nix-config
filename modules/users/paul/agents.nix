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
          autoCompactWindow = 1000000;
          cleanupPeriodDays = 36500;
          autoMemoryEnabled = false;
          syncClaudeAiSkills = false;
          switchModelsOnFlag = false;
          skipAutoPermissionPrompt = true;
          skipDangerousModePermissionPrompt = true;
          skipWorkflowUsageWarning = true;
          attribution = {
            commit = "";
            pr = "";
            sessionUrl = false;
          };
          enabledPlugins."frontend-design@claude-plugins-official" = true;
          permissions.deny = [ "mcp__claude_ai_Claude_Docs" ];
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
