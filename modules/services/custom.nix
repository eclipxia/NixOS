# Your own systemd services (Linux only; imported from modules/nixos).
#   myConfig.services.custom.backup = {
#     script = "rsync -a ~/Documents/ /mnt/data/backup/";
#     path = [ pkgs.rsync ];
#     schedule = "daily"; # leave out to run all the time
#   };
# It runs as your user unless `system = true` (root). Anything else systemd
# offers goes in serviceConfig.
#   systemctl --user status backup     journalctl --user -u backup
{
  config,
  lib,
  username,
  ...
}:
let
  service = lib.types.submodule (
    { name, ... }:
    {
      options = {
        description = lib.mkOption {
          type = lib.types.str;
          default = name;
          description = "Shown by systemctl status.";
        };
        script = lib.mkOption {
          type = lib.types.lines;
          description = "Shell commands to run.";
        };
        path = lib.mkOption {
          type = lib.types.listOf lib.types.package;
          default = [ ];
          description = "Packages whose programs the script can call.";
        };
        schedule = lib.mkOption {
          type = lib.types.nullOr lib.types.str;
          default = null;
          example = "*-*-* 03:00:00";
          description = ''
            When to run, as a systemd OnCalendar value (see man systemd.time).
            A run missed while powered off happens at the next start. Null runs
            the service at boot (system) or login (user) and keeps it up.
          '';
        };
        system = lib.mkEnableOption "running as a root system service instead of a user one";
        restart = lib.mkOption {
          type = lib.types.enum [
            "no"
            "on-failure"
            "always"
          ];
          default = "on-failure";
          description = "When to restart it. Scheduled services cannot use always.";
        };
        serviceConfig = lib.mkOption {
          type = lib.types.attrs;
          default = { };
          example = {
            WorkingDirectory = "/mnt/data";
          };
          description = "Extra [Service] settings.";
        };
      };
    }
  );

  cfg = config.myConfig.services.custom;
  system = lib.filterAttrs (_: s: s.system) cfg;
  user = lib.filterAttrs (_: s: !s.system) cfg;
  scheduled = lib.filterAttrs (_: s: s.schedule != null) cfg;

  unit = target: s: {
    inherit (s) description script path;
    wantedBy = lib.optional (s.schedule == null) target;
    startAt = lib.optional (s.schedule != null) s.schedule;
    serviceConfig = {
      Type = if s.schedule == null then "simple" else "oneshot";
      Restart = s.restart;
      RestartSec = 5;
    }
    // s.serviceConfig;
  };

  persistent = _: _: { timerConfig.Persistent = true; };
in
{
  options.myConfig.services.custom = lib.mkOption {
    type = lib.types.attrsOf service;
    default = { };
    description = "Your own systemd services, by unit name.";
  };

  config = {
    assertions = lib.mapAttrsToList (name: s: {
      assertion = s.restart != "always";
      message = "myConfig.services.custom.${name}: a scheduled service cannot use restart = \"always\".";
    }) scheduled;

    systemd.services = lib.mapAttrs (_: unit "multi-user.target") system;
    systemd.timers = lib.mapAttrs persistent (lib.filterAttrs (_: s: s.system) scheduled);

    # User units are shared by every account; only start them for the main one.
    systemd.user.services = lib.mapAttrs (
      _: s: unit "default.target" s // { unitConfig.ConditionUser = username; }
    ) user;
    systemd.user.timers = lib.mapAttrs persistent (lib.filterAttrs (_: s: !s.system) scheduled);
  };
}
