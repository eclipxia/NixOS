{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.myConfig.security.networkMonitoring;
  inherit (lib) mkOption types;
in
{
  options.myConfig.security.networkMonitoring = {
    enable = lib.mkEnableOption "network inspection tools";
    packages = mkOption {
      type = types.listOf types.package;
      default = with pkgs; [
        tcpdump
        nmap
        iftop
        nethogs
        mtr
      ];
      description = "Tools to install. Replaces the defaults when set.";
    };
    extraPackages = mkOption {
      type = types.listOf types.package;
      default = [ ];
      description = "Tools added to `packages`.";
    };
    fail2ban = {
      enable = lib.mkEnableOption "fail2ban (bans hosts that brute-force services)";
      maxRetry = mkOption {
        type = types.int;
        default = 5;
        description = "Failures before a ban.";
      };
      banTime = mkOption {
        type = types.str;
        default = "1h";
        description = "How long a ban lasts.";
      };
      ignoreIP = mkOption {
        type = types.listOf types.str;
        default = [ ];
        example = [ "192.168.0.0/16" ];
        description = "Addresses and networks never banned.";
      };
      jails = mkOption {
        type = types.attrsOf types.anything;
        default = { };
        description = "Extra jails, passed to services.fail2ban.jails.";
      };
    };
  };

  config = lib.mkIf cfg.enable {
    environment.systemPackages = cfg.packages ++ cfg.extraPackages;

    services.fail2ban = lib.mkIf cfg.fail2ban.enable {
      enable = true;
      maxretry = cfg.fail2ban.maxRetry;
      bantime = cfg.fail2ban.banTime;
      inherit (cfg.fail2ban) ignoreIP jails;
    };
  };
}
