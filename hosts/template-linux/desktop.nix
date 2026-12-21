# Pick window managers; portals, audio, polkit and the login manager follow.
{
  myConfig.desktops = {
    hyprland.enable = false;
    niri.enable = false;
    sway.enable = false;
    i3.enable = false;

    displayManager = "greetd"; # greetd | sddm | none (start from a TTY)

    audio.lowLatency = false;
    bluetooth.enable = false;
    bar = {
      waybar.enable = false; # Wayland window managers
      polybar.enable = false; # i3
      quickshell.enable = false; # niri, config from the quickshell-config input
    };
    printers = {
      enable = false;
      scanning.enable = false;
    };

    filemanagers = {
      default = null; # "thunar" | "nautilus" | "dolphin" | "pcmanfm" | "yazi"
      terminal = null; # e.g. "kitty", used by "Open terminal here"
      thunar.enable = false;
      nautilus.enable = false;
      dolphin.enable = false;
      pcmanfm.enable = false;
      yazi.enable = false;
    };
  };
}
