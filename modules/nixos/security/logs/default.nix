{ config, lib, ... }:
let
  cfg = config.myConfig.security.logs;
  inherit (lib) mkOption types;
in
{
  options.myConfig.security.logs = {
    enable = lib.mkEnableOption "persistent, size-limited journal";
    maxUse = mkOption {
      type = types.str;
      default = "1G";
      description = "journald SystemMaxUse.";
    };
    retention = mkOption {
      type = types.str;
      default = "1month";
      description = "journald MaxRetentionSec.";
    };
    compress = mkOption {
      type = types.bool;
      default = true;
      description = "Compress large journal entries.";
    };
    forwardToSyslog = mkOption {
      type = types.bool;
      default = false;
      description = "Forward journal messages to a syslog daemon.";
    };
    audit = {
      enable = lib.mkEnableOption "the Linux audit daemon (auditd)";
      rules = mkOption {
        type = types.listOf types.str;
        default = [
          "-w /etc/passwd -p wa -k identity"
          "-w /etc/shadow -p wa -k identity"
          "-w /etc/sudoers -p wa -k sudo"
          "-w /etc/ssh/sshd_config -p wa -k sshd"
        ];
        description = "auditctl rules. Replaces the defaults when set.";
      };
      extraRules = mkOption {
        type = types.listOf types.str;
        default = [ ];
        description = "auditctl rules added after `rules`.";
      };
      backlogLimit = mkOption {
        type = types.int;
        default = 8192;
        description = "Audit backlog size.";
      };
    };
  };

  config = lib.mkIf cfg.enable {
    services.journald = {
      settings.Journal = {
        Storage = "persistent";
        SystemMaxUse = cfg.maxUse;
        MaxRetentionSec = cfg.retention;
        Compress = if cfg.compress then "yes" else "no";
        ForwardToSyslog = if cfg.forwardToSyslog then "yes" else "no";
      };
    };

    security.auditd.enable = cfg.audit.enable;
    security.audit = lib.mkIf cfg.audit.enable {
      enable = true;
      rules = cfg.audit.rules ++ cfg.audit.extraRules;
      inherit (cfg.audit) backlogLimit;
    };
  };
}
