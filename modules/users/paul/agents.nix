_: {
  den.aspects.agents.homeManager =
    { pkgs, ... }:
    {
      home.packages = with pkgs; [
        bun
        uv
      ];

      # T3 Code installs and updates the agents in ~/.local/bin; Nix only carries their configuration.
      home.sessionPath = [ "$HOME/.local/bin" ];

      programs.claude-code = {
        enable = true;
        package = null;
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
        package = null;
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

      home.file = {
        ".gemini/AGENTS.md".source = ./AGENTS.md;
        # agy ignores a skill whose folder or SKILL.md is a symlink; a symlink to the whole skills folder works.
        ".gemini/config/skills".source = ./skills;
      };
    };
}
