# Chat and messaging apps.
{
  myConfig.social = {
    signal.enable = false;
    telegram.enable = true;
    vesktop = {
      enable = true; # Discord with Vencord
      # One option per Vencord plugin (null = leave as Vesktop has it); see
      # modules/social/vesktop-plugins.nix for the names.
      plugins.MessageLogger.enable = true;
      # plugins.Experiments.enable = false;
      plugins."WebRichPresence (arRPC)".enable = true; # names with spaces need quotes
      # themes.midnight.source = ./midnight.theme.css; # linked into ~/.config/vesktop/themes
      # themeLinks = [ "https://example.com/theme.css" ]; # online themes
      # quickCss = "body { font-size: 15px; }";
      # settings.transparent = true; # anything else in settings.json
    };
    equibop.enable = false; # Discord with Equicord
  };
}
