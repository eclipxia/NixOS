# niri, shipping the config kept next to this file as /etc/niri/config.kdl.
# niri reads it when the user has no ~/.config/niri/config.kdl.
{
  config,
  lib,
  pkgs,
  username,
  ...
}:
let
  cfg = config.myConfig.desktops.niri;
  shipped = cfg.configFile == ./config.kdl;

  inherit (config.myConfig.desktops) cursor;

  # Settings that come from options are appended to the config file.
  # niri has no wallpaper setting, so a line starts swaybg. "${...}" copies a
  # Nix path to the store and leaves a string as it is.
  wallpaperLines = lib.optionalString (cfg.wallpaper != null) ''
    spawn-at-startup "swaybg" "-i" ${builtins.toJSON "${cfg.wallpaper}"} "-m" "fill"
  '';
  # Only for the shipped config: another one may have its own cursor section.
  cursorLines = lib.optionalString (shipped && cursor.enable) ''
    cursor {
        xcursor-theme ${builtins.toJSON cursor.theme}
        xcursor-size ${toString cursor.size}
    }
  '';
  extraLines = wallpaperLines + cursorLines;

  # rofi only reads config.rasi from ~/.config/rofi, never /etc/xdg, so the
  # shipped theme is passed with -config. Flags given on the command line
  # come later and win.
  rofiThemed = pkgs.symlinkJoin {
    name = "rofi-themed";
    paths = [ pkgs.rofi ];
    nativeBuildInputs = [ pkgs.makeWrapper ];
    postBuild = "wrapProgram $out/bin/rofi --add-flags '-config ${./rofi.rasi}'";
  };
in
{
  options.myConfig.desktops.niri = {
    enable = lib.mkEnableOption "niri (Wayland)";

    configFile = lib.mkOption {
      type = lib.types.nullOr lib.types.path;
      default = ./config.kdl;
      description = ''
        System-wide niri config. The default is modules/desktops/wayland/niri/config.kdl,
        which also installs the tools it calls and turns on the Quickshell bar;
        null leaves niri on its built-in default.
      '';
    };

    wallpaper = lib.mkOption {
      type = lib.types.nullOr lib.types.path;
      default = if shipped then "/home/${username}/Pictures/image.png" else null;
      defaultText = lib.literalMD "`~/Pictures/image.png` with the shipped config, otherwise null";
      example = lib.literalExpression "./wallpaper.png";
      description = ''
        Image swaybg shows, scaled to fill every screen. A Nix path (./wallpaper.png)
        is copied into the store; an absolute path in quotes is read from disk
        at login. null sets no wallpaper. Needs configFile.
      '';
    };
  };

  config = lib.mkIf cfg.enable (
    lib.mkMerge [
      {
        # The niri module already wires xdg-desktop-portal-gnome (screencast via
        # PipeWire), the GTK portal and Nautilus for the gnome file chooser.
        programs.niri.enable = true;
        # If this portal starts before niri's D-Bus services are up, it logs
        # "Non-compatible display server, exposing settings only" and drops
        # ScreenCast, so Discord's screen share picker never works.
        systemd.user.services.xdg-desktop-portal-gnome = {
          after = [ "niri.service" ];
          wants = [ "niri.service" ];
        };
        # niri starts this from PATH for X11 apps (Steam); the module doesn't.
        environment.systemPackages = [ pkgs.xwayland-satellite ];

        assertions = [
          {
            assertion = cfg.wallpaper == null || cfg.configFile != null;
            message = "myConfig.desktops.niri.wallpaper needs niri.configFile (it is started from that config).";
          }
        ];
      }

      (lib.mkIf (cfg.configFile != null) {
        environment.etc."niri/config.kdl".source =
          if extraLines == "" then
            cfg.configFile
          else
            pkgs.writeText "niri-config.kdl" (builtins.readFile cfg.configFile + "\n" + extraLines);
      })

      (lib.mkIf (cfg.wallpaper != null) {
        environment.systemPackages = [ pkgs.swaybg ];
      })

      # What config.kdl spawns. Browsers, the file manager and the password
      # manager are left to their own options.
      (lib.mkIf shipped {
        myConfig.desktops.bar.quickshell.enable = lib.mkDefault true;

        environment.systemPackages = with pkgs; [
          kitty
          rofiThemed
          swaylock
          cliphist
          wl-clipboard
          brightnessctl
          networkmanagerapplet
          qt6Packages.qt6ct
        ];
        security.pam.services.swaylock = { };
      })
    ]
  );
}
