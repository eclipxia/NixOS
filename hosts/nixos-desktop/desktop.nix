# Pick window managers; portals, audio, polkit and the login manager follow.
{
  myConfig.desktops = {
    niri.enable = true; # the niri-config flake's config.kdl and the Quickshell bar

    kitty.enable = true; # JetBrainsMono Nerd Font, Dracula colors on a black background
    theme.monochrome.enable = true; # black and white dark GTK + Qt
    bluetooth.enable = true;

    printers = {
      enable = true;
      scanning.enable = true;
    };

    filemanagers = {
      default = "dolphin"; # "thunar" | "nautilus" | "dolphin" | "pcmanfm" | "yazi"
      terminal = "kitty"; # used by "Open terminal here"
      dolphin.enable = true;
    };
  };
}
