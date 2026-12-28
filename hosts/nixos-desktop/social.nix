# Chat and messaging apps.
{
  myConfig.social = {
    signal.enable = false;
    telegram.enable = true;
    vesktop = {
      enable = true; # Discord with Vencord
      # One option per Vencord plugin (null = leave as Vesktop has it); see
      # modules/social/vesktop-plugins.nix for the names.
      plugins = {
        AlwaysExpandRoles.enable = true;
        BetterFolders.enable = true;
        BetterGifPicker.enable = true;
        BetterRoleContext.enable = true;
        BetterRoleDot.enable = true;
        BetterSearch.enable = true;
        BetterSessions.enable = true;
        BiggerStreamPreview.enable = true;
        CallTimer.enable = true;
        ClearURLs.enable = true;
        CustomRPC.enable = true;
        FakeNitro.enable = true;
        GifPaste.enable = true;
        ImplicitRelationships.enable = true;
        MessageLogger.enable = true;
        NoProfileThemes.enable = true;
        PermissionFreeWill.enable = true;
        PermissionsViewer.enable = true;
        ShowConnections.enable = true;
        ShowHiddenChannels.enable = true;
        ShowHiddenThings.enable = true;
        VolumeBooster.enable = true;
      };
      # plugins.Experiments.enable = false;
      # Off: that plugin is for Discord Web and dials a standalone arRPC on :1337 ("Failed to connect to arRPC").
      plugins."WebRichPresence (arRPC)".enable = false; # names with spaces need quotes
      appSettings.arRPC = true; # Vesktop's built-in arRPC: Rich Presence from programs and games
      # themes.midnight.source = ./midnight.theme.css; # linked into ~/.config/vesktop/themes
      # Server list across the top instead of the left; upstream HorizontalServerList CSS, inlined (class hashes checked against current Discord)
      themes.horizontal-server-list.source = ./horizontal-server-list.theme.css;
      themeLinks = [ ]; # clears the old remote link from settings.json
      # BetterFolders' sidebar mode adds a grid column that breaks the horizontal server list
      settings.plugins.BetterFolders.sidebar = false;
      # quickCss = "body { font-size: 15px; }";
      # settings.transparent = true; # anything else in settings.json
    };
    equibop.enable = false; # Discord with Equicord
  };
}
