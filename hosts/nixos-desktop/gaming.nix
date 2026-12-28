# Steam, Proton and the usual gaming extras. Needs a GPU driver from graphics.nix.
{
  myConfig.gaming = {
    gamemode.enable = true;
    launchers = {
      steam.enable = true; # Proton GE included
      prismlauncher = {
        enable = true;
        dataDir = "~/Games/minecraft"; # where accounts, settings and mods live
        instancesDir = "~/data/minecraft"; # existing instances (26.2, Manetee), linked in as <dataDir>/instances
      };
    };
  };
}
