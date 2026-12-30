# Chat and messaging apps.
{
  myConfig.social = {
    telegram.enable = true;
    signal.enable = true;
    vesktop = {
      enable = true; # Discord with Vencord
      # The module turns on a default set of plugins (modules/social/default.nix).
      appSettings.arRPC = true; # Vesktop's built-in arRPC: Rich Presence from programs and games
      # Server list across the top instead of the left; upstream HorizontalServerList CSS, inlined (class hashes checked against current Discord)
      themes.horizontal-server-list.source = ./horizontal-server-list.theme.css;
      themeLinks = [ ]; # clears the old remote link from settings.json
      # BetterFolders' sidebar mode adds a grid column that breaks the horizontal server list
      settings.plugins.BetterFolders.sidebar = false;
    };
  };
}
