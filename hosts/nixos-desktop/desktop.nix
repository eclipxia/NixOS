# Pick window managers; portals, audio, polkit and the login manager follow.
{
  myConfig.desktops = {
    hyprland.enable = false;
    niri.enable = true; # ships the niri-config flake's config.kdl
    # niri.configFile = null; # niri's built-in default instead
    niri.wallpaper = "/home/eclipxia/Pictures/image.png"; # or "/home/me/Pictures/x.png", null = none
    sway.enable = false;
    i3.enable = false;

    displayManager = "greetd"; # greetd | sddm | none (start from a TTY)

    fonts.enable = true; # Noto, emoji, JetBrains Mono Nerd Font
    # fonts.families.firaCode.enable = true; # more in common/fonts.nix
    # fonts.defaults.monospace = "FiraCode Nerd Font";
    cursor = {
      enable = true;
      # package = pkgs.bibata-cursors; # needs { pkgs, ... }: at the top of this file
      # theme = "Bibata-Modern-Classic";
      size = 24;
    };
    kitty.enable = true; # JetBrainsMono Nerd Font, Dracula colors on a black background
    theme.monochrome.enable = true; # black and white dark GTK + Qt
    # extraPackages = with pkgs; [ wl-clipboard grim slurp ]; # replaces the default desktop utilities
    # portals.extraPortals = [ ]; # more xdg-desktop-portal backends

    audio = {
      # enable = true; # PipeWire; defaults to on when any window manager is enabled
      lowLatency = false;
      jack.enable = false; # pw-jack wrapper for pro-audio tools
      support32Bit = true; # Steam, Wine
      controlPanel = true; # pavucontrol
    };

    bluetooth = {
      enable = true;
      powerOnBoot = true;
      gui = true; # Blueman manager and tray applet
      experimental = false; # battery level for some devices
    };

    bar = {
      waybar.enable = false; # Wayland window managers
      polybar.enable = false; # i3
      quickshell.enable = true; # niri, config from the quickshell-config input
    };
    printers = {
      enable = true;
      # drivers = with pkgs; [ gutenprint cups-filters hplip ]; # replaces the defaults
      discovery = true; # Avahi/mDNS, opens UDP 5353
      gui = true; # system-config-printer
      scanning = {
        enable = true;
        # backends = with pkgs; [ hplipWithPlugin ];
      };
    };

    filemanagers = {
      default = "dolphin"; # "thunar" | "nautilus" | "dolphin" | "pcmanfm" | "yazi"
      terminal = "kitty"; # e.g. "kitty", used by "Open terminal here"
      showHidden = false; # nautilus, pcmanfm, yazi
      thumbnails = true; # video, PDF, office files
      archives = true; # 7z, unrar, zip tools
      filesystems = true; # NTFS, exFAT, FAT tools

      thunar = {
        enable = false;
        # plugins = with pkgs; [ thunar-archive-plugin thunar-volman thunar-media-tags-plugin ];
        # archiveManager = pkgs.file-roller;
        # customActions = [ { name = "Edit"; description = "Open in nvim"; command = "nvim %f"; } ];
      };
      nautilus = {
        enable = false;
        view = "list-view"; # icon-view | list-view
        sortDirectoriesFirst = true;
        # archiveManager = pkgs.file-roller;
      };
      dolphin = {
        enable = true;
        openWithMenu = true; # pulls in plasma-workspace (large)
      };
      pcmanfm.enable = false;
      yazi = {
        enable = false;
        sortBy = "natural"; # natural | alphabetical | mtime | size | extension
        previewTools = true; # ffmpeg, 7z, jq, poppler, fd, ripgrep, ...
        # settings = { }; # extra yazi.toml
        # keymap = { }; # keymap.toml
        # theme = { }; # theme.toml
      };
    };
  };
}
