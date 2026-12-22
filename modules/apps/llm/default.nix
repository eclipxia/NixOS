# AI assistants: terminal agents and desktop apps.
#   myConfig.apps.llm.claude-code.enable = true;
{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.myConfig.apps.llm;

  apps = {
    claude-code = {
      description = "Claude Code (terminal)";
      package = pkgs.claude-code;
    };
    claude-desktop = {
      description = "Claude desktop app (x86_64 Linux only)";
      package = pkgs.callPackage ./claude-desktop.nix { };
    };
    codex = {
      description = "OpenAI Codex CLI (terminal)";
      package = pkgs.codex;
    };
    chatgpt = {
      description = "ChatGPT desktop app, which includes Codex";
      package = pkgs.chatgpt;
    };
    opencode = {
      description = "opencode (terminal)";
      package = pkgs.opencode;
    };
    opencode-desktop = {
      description = "opencode desktop app";
      package = pkgs.opencode-desktop;
    };
  };

  enabled = lib.filter (name: cfg.${name}.enable) (lib.attrNames apps);
in
{
  options.myConfig.apps.llm = lib.mapAttrs (_: app: {
    enable = lib.mkEnableOption app.description;
  }) apps;

  config.environment.systemPackages = map (name: apps.${name}.package) enabled;
}
