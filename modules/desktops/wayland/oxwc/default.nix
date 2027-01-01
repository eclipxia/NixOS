# oxwc, from the oxwc flake input, with config.lua here as the default config:
# a translation of the niri one.
{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.myConfig.desktops.oxwc;
  # Patched to keep rofi, the clipboard menu and notifications out of screen
  # captures, and to tell the bar which windows are on which workspace. An oxwc
  # update can stop the patch applying.
  package = inputs.oxwc.packages.${pkgs.stdenv.hostPlatform.system}.default.overrideAttrs (old: {
    patches = (old.patches or [ ]) ++ [ ./capture-and-bar.patch ];
  });
  shipped = toString cfg.configFile == toString ./config.lua;

  # Run by oxwc once it is up. Starting the target brings up the bar, the polkit
  # agent and everything else tied to graphical-session.target.
  startup = lib.concatStringsSep "; " (
    [
      "dbus-update-activation-environment --systemd WAYLAND_DISPLAY DISPLAY XDG_CURRENT_DESKTOP XDG_SESSION_TYPE OXWC_SOCKET"
      "systemctl --user start oxwc-session.target"
    ]
    ++ lib.optional (cfg.wallpaper != null) "swaybg -i ${lib.escapeShellArg "${cfg.wallpaper}"} -m fill"
  );

  # oxwc has no system-wide config path, so pass ours unless the user has one.
  launcher = pkgs.writeShellScript "oxwc-session" ''
    export QT_QPA_PLATFORMTHEME=qt6ct
    args=()
    if [ ! -e "$HOME/.config/oxwc/config.lua" ]; then
      args=(-c ${cfg.configFile})
    fi
    ${lib.getExe package} "''${args[@]}" -s ${lib.escapeShellArg startup}
    status=$?
    # Stop the session units so the next login starts them afresh.
    systemctl --user stop oxwc-session.target
    systemctl --user unset-environment WAYLAND_DISPLAY DISPLAY XDG_CURRENT_DESKTOP XDG_SESSION_TYPE OXWC_SOCKET
    exit $status
  '';

  # The package installs no session file, so the login manager needs this one.
  session =
    (pkgs.writeTextDir "share/wayland-sessions/oxwc.desktop" ''
      [Desktop Entry]
      Name=oxwc
      Comment=A dynamic Wayland compositor configured in Lua
      Exec=${launcher}
      Type=Application
      DesktopNames=oxwc
    '').overrideAttrs
      { passthru.providedSessions = [ "oxwc" ]; };
in
{
  options.myConfig.desktops.oxwc = {
    enable = lib.mkEnableOption "oxwc (Wayland)";

    configFile = lib.mkOption {
      type = lib.types.path;
      default = ./config.lua;
      defaultText = lib.literalMD "`config.lua` next to this module";
      description = "Config used when the user has no ~/.config/oxwc/config.lua.";
    };

    wallpaper = lib.mkOption {
      type = lib.types.nullOr lib.types.path;
      default = config.myConfig.desktops.niri.wallpaper;
      defaultText = lib.literalExpression "config.myConfig.desktops.niri.wallpaper";
      description = "Image swaybg shows. null sets no wallpaper.";
    };
  };

  config = lib.mkIf cfg.enable {
    # What the shipped config and the session script call.
    environment.systemPackages = with pkgs; [
      package
      xwayland
      kitty
      # niri-config installs a themed rofi; let that one win.
      (lib.lowPrio rofi)
      swaylock
      swaybg
      cliphist
      wl-clipboard
      grim
      slurp
      brightnessctl
      networkmanagerapplet
      qt6Packages.qt6ct
    ];
    security.pam.services.swaylock = { };
    myConfig.desktops.bar.quickshell.enable = lib.mkIf shipped (lib.mkDefault true);

    systemd.user.targets.oxwc-session = {
      description = "oxwc session";
      bindsTo = [ "graphical-session.target" ];
      wants = [ "graphical-session-pre.target" ];
      after = [ "graphical-session-pre.target" ];
    };

    services.displayManager.sessionPackages = [ session ];

    hardware.graphics.enable = true;
    # wlroots portal for screencast/screenshot; oxwc speaks the same protocol.
    xdg.portal.wlr.enable = true;
    xdg.portal.config.oxwc = {
      default = [ "gtk" ];
      "org.freedesktop.impl.portal.ScreenCast" = [ "wlr" ];
      "org.freedesktop.impl.portal.Screenshot" = [ "wlr" ];
      # Passwords for apps (gnome-keyring is on system-wide, see common/services.nix).
      "org.freedesktop.impl.portal.Secret" = [ "gnome-keyring" ];
    };
  };
}
