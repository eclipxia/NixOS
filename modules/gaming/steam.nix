# Steam with Proton. Firewall ports are opened through the myConfig firewall,
# limited to myConfig.gaming.lanSources, never to the whole internet.
{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.myConfig.gaming.launchers.steam;
  inherit (config.myConfig.gaming) lanSources;
  mkRule = enable: rule: lib.mkIf enable rule;
in
{
  options.myConfig.gaming.launchers.steam = {
    enable = lib.mkEnableOption "Steam (also turns on 32-bit graphics)";
    protonGE.enable = lib.mkEnableOption "Proton-GE as an extra compatibility tool" // {
      default = true;
    };
    protontricks.enable = lib.mkEnableOption "protontricks (winetricks for Proton prefixes)";
    remotePlay.enable = lib.mkEnableOption "Steam Remote Play / Steam Link from the local network";
    dedicatedServer.enable = lib.mkEnableOption "hosting dedicated game servers from the local network";
    localTransfers.enable = lib.mkEnableOption "local network game transfers";
    gamescopeSession.enable = lib.mkEnableOption "a Steam Big Picture session in gamescope (pick it from the login manager)";
    crashDumpMaxMiB = lib.mkOption {
      type = lib.types.nullOr lib.types.ints.positive;
      default = 256;
      description = ''
        Largest core dump kept when Steam or a game it started crashes;
        systemd-coredump cuts off the rest. null leaves it unlimited.
      '';
    };
  };

  config = lib.mkIf cfg.enable {
    programs.steam = {
      enable = true;
      # ulimit -c counts in KiB, and everything Steam starts inherits it.
      package = lib.mkIf (cfg.crashDumpMaxMiB != null) (
        pkgs.steam.override { extraProfile = "ulimit -S -c ${toString (cfg.crashDumpMaxMiB * 1024)}"; }
      );
      extraCompatPackages = lib.optional cfg.protonGE.enable pkgs.proton-ge-bin;
      protontricks.enable = cfg.protontricks.enable;
      gamescopeSession.enable = cfg.gamescopeSession.enable;
    };

    myConfig.security.firewall.rules = {
      steam-remote-play = mkRule cfg.remotePlay.enable {
        tcp = [
          27036
          27037
        ];
        udp = lib.range 27031 27036;
        from = lanSources;
      };
      steam-dedicated-server = mkRule cfg.dedicatedServer.enable {
        tcp = [ 27015 ];
        udp = [ 27015 ];
        from = lanSources;
      };
      steam-local-transfers = mkRule cfg.localTransfers.enable {
        tcp = [ 27040 ];
        from = lanSources;
      };
    };
  };
}
