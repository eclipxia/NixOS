# Steam, Proton and the usual gaming extras. Needs a GPU driver from graphics.nix.
{
  myConfig.gaming = {
    gamemode.enable = true;
    gamescope.enable = false;
    mangohud.enable = false;
    goverlay.enable = false;
    protonup.enable = false;
    launchers = {
      steam = {
        enable = true;
        protonGE.enable = true; # extra Proton build, often fixes games stock Proton can't
        protontricks.enable = false;
        remotePlay.enable = false; # LAN only, via myConfig.security.firewall
        dedicatedServer.enable = false;
        localTransfers.enable = false;
        gamescopeSession.enable = false;
      };
      lutris.enable = false;
      heroic.enable = false;
      bottles.enable = false;
      prismlauncher = {
        enable = true;
        dataDir = "~/Games/minecraft"; # where accounts, settings and mods live
        instancesDir = "~/data/minecraft"; # existing instances (26.2, Manetee), linked in as <dataDir>/instances
      };
    };
    controllers = {
      udevRules.enable = false;
      xboxWireless.enable = false;
      xboxBluetooth.enable = false;
    };
    streaming.sunshine.enable = false;
    tweaks = {
      maxMapCount = false;
      graphics32 = false;
    };
    # lanSources = [ "192.168.1.0/24" ]; # who may reach Remote Play / Sunshine
  };
}
