{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.myConfig.security.antivirus;
  inherit (lib) mkOption types;
in
{
  options.myConfig.security.antivirus = {
    enable = lib.mkEnableOption "ClamAV (daemon + signature updates)";
    updateInterval = mkOption {
      type = types.str;
      default = "hourly";
      description = "systemd calendar expression for freshclam.";
    };
    daemonSettings = mkOption {
      type = types.attrsOf types.anything;
      default = { };
      example.MaxFileSize = "100M";
      description = "Extra clamd.conf settings.";
    };
    scan = {
      enable = lib.mkEnableOption "a scheduled scan";
      paths = mkOption {
        type = types.listOf types.str;
        default = [ "/home" ];
        description = "Directories to scan.";
      };
      schedule = mkOption {
        type = types.str;
        default = "weekly";
        description = "systemd calendar expression for the scan.";
      };
      excludes = mkOption {
        type = types.listOf types.str;
        default = [ ];
        description = "Regexes of paths to skip.";
      };
    };
  };

  config = lib.mkIf cfg.enable {
    services.clamav = {
      daemon = {
        enable = true;
        settings = cfg.daemonSettings;
      };
      updater = {
        enable = true;
        interval = cfg.updateInterval;
      };
    };

    systemd.services.clamav-scan = lib.mkIf cfg.scan.enable {
      description = "Scheduled ClamAV scan";
      after = [ "clamav-daemon.service" ];
      requires = [ "clamav-daemon.service" ];
      serviceConfig = {
        Type = "oneshot";
        Nice = 19;
        IOSchedulingClass = "idle";
        ExecStart = ''
          ${pkgs.clamav}/bin/clamdscan --fdpass --multiscan ${
            lib.concatMapStringsSep " " (e: "--exclude=${lib.escapeShellArg e}") cfg.scan.excludes
          } ${lib.escapeShellArgs cfg.scan.paths}
        '';
      };
    };
    systemd.timers.clamav-scan = lib.mkIf cfg.scan.enable {
      wantedBy = [ "timers.target" ];
      timerConfig = {
        OnCalendar = cfg.scan.schedule;
        Persistent = true;
      };
    };
  };
}
