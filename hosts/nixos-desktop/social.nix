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
      };
      # plugins.Experiments.enable = false;
      plugins."WebRichPresence (arRPC)".enable = true; # names with spaces need quotes
      appSettings.arRPC = true; # Rich Presence from programs and games (needs WebRichPresence above)
      # themes.midnight.source = ./midnight.theme.css; # linked into ~/.config/vesktop/themes
      themeLinks = [
        # Server list across the top instead of the left
        "https://discordstyles.github.io/HorizontalServerList/HorizontalServerList.theme.css"
      ];
      # quickCss = "body { font-size: 15px; }";
      # settings.transparent = true; # anything else in settings.json
    };
    equibop.enable = false; # Discord with Equicord
  };
}
