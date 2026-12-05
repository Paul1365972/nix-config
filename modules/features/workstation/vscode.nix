_: {
  den.aspects.workstation.homeManager =
    { pkgs, ... }:
    {
      programs.vscode = {
        enable = true;
        package = pkgs.vscode.override { commandLineArgs = "--password-store=gnome-libsecret"; };

        profiles.default = {
          enableUpdateCheck = false;
          mutableUserSettings = true;

          extensions = with pkgs.vscode-extensions; [
            anthropic.claude-code
            astro-build.astro-vscode
            biomejs.biome
            fill-labs.dependi
            github.vscode-github-actions
            james-yu.latex-workshop
            jnoortheen.nix-ide
            ms-python.debugpy
            ms-python.python
            ms-python.vscode-pylance
            ms-python.vscode-python-envs
            rust-lang.rust-analyzer
            tamasfe.even-better-toml
            ziglang.vscode-zig
          ];

          userSettings = {
            "biome.suggestInstallingGlobally" = false;
            "chat.disableAIFeatures" = true;
            "diffEditor.ignoreTrimWhitespace" = false;
            "editor.accessibilitySupport" = "off";
            "editor.lineNumbers" = "relative";
            "editor.unicodeHighlight.nonBasicASCII" = true;
            "explorer.confirmDelete" = false;
            "files.autoSave" = "afterDelay";
            "files.insertFinalNewline" = true;
            "files.trimTrailingWhitespace" = true;
            "git.blame.editorDecoration.enabled" = true;
            "git.confirmSync" = false;
            "git.enableSmartCommit" = true;
            "latex-workshop.latex.autoBuild.run" = "onSave";
            "latex-workshop.latex.recipe.default" = "tectonic";
            "latex-workshop.latex.tools" = [
              {
                name = "tectonic";
                command = "tectonic";
                args = [
                  "--untrusted"
                  "%DOC%.tex"
                ];
                env = { };
              }
            ];
            "nix.enableLanguageServer" = true;
            "nix.serverPath" = "nixd";
            "nix.serverSettings".nixd.formatting.command = [ "nixfmt" ];
            "telemetry.telemetryLevel" = "off";
            "typescript.enablePromptUseWorkspaceTsdk" = true;
            "workbench.secondarySideBar.defaultVisibility" = "hidden";
          };

          keybindings = [
            {
              key = "shift+enter";
              command = "workbench.action.terminal.sendSequence";
              args.text = builtins.fromJSON ''"\u001b\r"'';
              when = "terminalFocus";
            }
          ];
        };
      };
    };
}
