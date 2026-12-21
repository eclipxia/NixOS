# Quickshell bar. The config itself lives in the quickshell-config flake input;
# its module installs `qs-bar` (quickshell with that config and its runtime
# tools) and the font. This starts it with the graphical session.
{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.myConfig.desktops.bar.quickshell;
in
{
  imports = [ inputs.quickshell-config.nixosModules.default ];

  config = lib.mkIf cfg.enable {
    programs.qs-bar.enable = true;

    systemd.user.services.qs-bar = {
      description = "Quickshell bar";
      wantedBy = [ "graphical-session.target" ];
      partOf = [ "graphical-session.target" ];
      after = [ "graphical-session.target" ];
      # niri, rofi, dolphin, kdeconnect and nvidia-smi are taken from the
      # system PATH on purpose (see the flake), so match what's running.
      path = [ "/run/current-system/sw" ];
      serviceConfig = {
        ExecStart = "${
          inputs.quickshell-config.packages.${pkgs.stdenv.hostPlatform.system}.default
        }/bin/qs-bar";
        Restart = "on-failure";
        RestartSec = 1;
      };
    };
  };
}
