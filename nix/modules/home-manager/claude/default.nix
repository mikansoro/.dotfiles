{ config, lib, pkgs, ... }:

let
  statusline = pkgs.writeShellApplication {
    name = "claude-statusline";
    runtimeInputs = [ pkgs.coreutils pkgs.jq pkgs.git ];
    text = builtins.readFile ./statusline.sh;
  };

  # Holds back a model-run `git commit` until the comment and doc lines it
  # adds have been re-read against the writing rules.
  commentAudit = pkgs.writeShellApplication {
    name = "claude-comment-audit";
    runtimeInputs = [ pkgs.coreutils pkgs.findutils pkgs.gawk pkgs.gnused pkgs.jq pkgs.git ];
    text = builtins.readFile ./reevaluate-comments-on-commit.sh;
  };
in
{
  config = lib.mkIf config.mikansoro.claude.enable (lib.mkMerge [
    {
      #home.packages = with pkgs; [
      #  really-unstable.nono
      #  really-unstable.beans
      #];
      
      programs.claude-code = lib.mkMerge [
        {
          enable = true;
          package = pkgs.unstable.claude-code;
          
          settings = {
            alwaysThinkingEnabled = true;
            fallbackModel = ["sonnet"];
            effortLevel = "high";
            # Top-level effortLevel in user settings is ignored for Opus 5.5 and newer.
            # Per-model form:
            # modelSettings."claude-opus-5-5".effortLevel = "high";
            spinnerTipsEnabled = false;
            idleCompaction = false;

            env = {
              CLAUDE_CODE_ENABLE_TELEMETRY = "0";
              CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC = "1";
            };
            attribution = {
              pullRequests = false;
              commits = false;
            };
            permissions = {
              deny = [
                "EnterWorktree"
                "ExitWorktree"
                "Bash(sops:*)"
                "Read(./.env)"

                # stop running find -- exec damnit. use ripgrep.
                "Bash(find *-exec grep*)"
                "Bash(find *-exec egrep*)"
                "Bash(find *-exec fgrep*)"
                "Bash(xargs *)"
                "Bash(find *|*xargs *grep*)"
                "Bash(find *|*xargs *egrep*)"
                "Bash(find *|*xargs *fgrep*)"
                "Bash(xargs -I{} sh*)"
              ];
            };
            statusLine = {
              type = "command";
              command = lib.getExe statusline;
            };
            hooks.PreToolUse = [
              {
                matcher = "Bash";
                # An `if` holds one rule, so each commit form has a handler.
                hooks = map
                  (rule: {
                    type = "command";
                    "if" = rule;
                    command = lib.getExe commentAudit;
                    timeout = 30;
                  })
                  [
                    "Bash(git commit *)"
                    "Bash(git -C * commit *)"
                    "Bash(git -c * commit *)"
                    "Bash(git --no-pager commit *)"
                  ];
              }
            ];
          };
          mcpServers = {
            atuin = {
              command = "${pkgs.atuin}/bin/atuin";
              args = [ "mcp" ];
            };
          };
          lspServers = {
            go = {
              command = "${pkgs.gopls}/bin/gopls"; 
              args = [ "serve" ];
              extensionToLanguage = {
                ".go" = "go";
              };
            };
            nix = {
              command = "${pkgs.nixd}/bin/nixd";
              extensionToLanguage = {
                ".nix" = "nix";
              };
            };
            python = {
              command = "${pkgs.basedpyright}/bin/basedpyright-langserver";
              args = [ "--stdio" ];
              extensionToLanguage = {
                ".py" = "python";
                ".pyi" = "python";
              };
            };
            typescript = {
              command = "${pkgs.vtsls}/bin/vtsls";
              args = [ "--stdio" ];
              extensionToLanguage = {
                ".ts" = "typescript";
                ".tsx" = "typescriptreact";
                ".js" = "javascript";
                ".jsx" = "javascriptreact";
              };
            };
            yaml = {
              command = "${pkgs.yaml-language-server}/bin/yaml-language-server";
              args = [ "--stdio" ];
              extensionToLanguage = {
                ".yaml" = "yaml";
                ".yml" = "yaml";
              };
            };
          };
        }
        
        (lib.mkIf (config.mikansoro.machineUsage == "personal") {
          mcpServers = {
            searxng = {
              command = "${pkgs.mcp-searxng}/bin/mcp-searxng";
              env.SEARXNG_URL = "https://searx.int.mikansystems.com/";
            };
          };
          settings = {
            # 1m context for opus-4-6 requires extra usage credits on "pro" tier
            model = "opus";
            permissions = {
              allow = [
                "mcp__plugin_claude-code-home-manager_searxng__*"
              ];
              deny = [
                "WebSearch(*)"
                "WebFetch(domain:*)"
                "Read(./secrets/**)"
              ];
            };
          };
        })
        
        (lib.mkIf (config.mikansoro.machineUsage == "work") {
          settings = {
            model = "opus";
          };
        })
      ];
    }
    
    #(lib.mkIf (config.mikansoro.machineUsage == "personal") {
    #  home.packages = with pkgs; [
    #    mcp-searxng
    #    (pkgs.writeShellScriptBin "claude-local" ''
    #      export ANTHROPIC_AUTH_TOKEN="ollama"
    #      export ANTHROPIC_API_KEY=""
    #      export ANTHROPIC_BASE_URL="http://ollama.int.mikansystems.com:11395"
    #      export ANTHROPIC_DEFAULT_OPUS_MODEL="qwen3.5-27b-code"
    #      export ANTHROPIC_DEFAULT_SONNET_MODEL="qwen3.5-27b-code"
    #      export ANTHROPIC_DEFAULT_HAIKU_MODEL="qwen3.5-27b-code"
    #      export CLAUDE_CODE_SUBAGENT_MODEL="qwen3.5-27b-code"
    #      export CLAUDE_CODE_DISABLE_EXPERIMENTAL_BETAS="1"
    #      exec claude "$@"
    #    '')
    #  ];
    #})
  ]);
}
  
  
