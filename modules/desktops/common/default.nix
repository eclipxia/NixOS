# What every desktop/window manager needs, switched on as soon as any one of
# myConfig.desktops.{hyprland,niri,sway,i3}.enable is true: portals, audio,
# polkit, keyring, login manager, fonts, Qt theming.
{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.myConfig.desktops;
  inherit (lib) mkOption types;

  waylandWMs = [
    "hyprland"
    "niri"
    "sway"
  ];
  anyWayland = lib.any (n: cfg.${n}.enable) waylandWMs;
  anyDesktop = anyWayland || cfg.i3.enable;

  sessions = config.services.displayManager.sessionData.desktops;
in
{
  options.myConfig.desktops = {
    displayManager = mkOption {
      type = types.enum [
        "none"
        "greetd"
        "sddm"
      ];
      default = "greetd";
      description = "Login manager. greetd runs tuigreet and lists every enabled session; none = start from a TTY.";
    };
    audio.enable = mkOption {
      type = types.bool;
      default = true;
      description = "PipeWire with WirePlumber, ALSA and PulseAudio compatibility.";
    };
    bluetooth.enable = lib.mkEnableOption "Bluetooth (BlueZ) and the Blueman applet";
    fonts.enable = mkOption {
      type = types.bool;
      default = true;
      description = "Noto, emoji and JetBrains Mono Nerd Font.";
    };
    extraPackages = mkOption {
      type = types.listOf types.package;
      default = with pkgs; [
        wl-clipboard
        grim
        slurp
        brightnessctl
        playerctl
        pavucontrol
        xdg-utils
        xdg-user-dirs
      ];
      description = "Desktop utilities installed with any desktop. Replaces the defaults when set.";
    };
    portals.extraPortals = mkOption {
      type = types.listOf types.package;
      default = [ ];
      description = "Additional xdg-desktop-portal backends.";
    };
  };

  config = lib.mkIf anyDesktop {
    xdg.portal = {
      enable = true;
      xdgOpenUsePortal = true;
      extraPortals = [ pkgs.xdg-desktop-portal-gtk ] ++ cfg.portals.extraPortals;
    };

    security.polkit.enable = true;
    # A polkit agent is needed or GUI privilege prompts silently fail.
    systemd.user.services.polkit-agent = {
      description = "Polkit authentication agent";
      wantedBy = [ "graphical-session.target" ];
      wants = [ "graphical-session.target" ];
      after = [ "graphical-session.target" ];
      serviceConfig = {
        Type = "simple";
        ExecStart = "${pkgs.polkit_gnome}/libexec/polkit-gnome-authentication-agent-1";
        Restart = "on-failure";
        RestartSec = 1;
      };
    };

    services = {
      dbus.enable = true;
      gnome.gnome-keyring.enable = true;
      gvfs.enable = true;
      udisks2.enable = true;
      upower.enable = true;
      pipewire = lib.mkIf cfg.audio.enable {
        enable = true;
        alsa.enable = true;
        alsa.support32Bit = true;
        pulse.enable = true;
        wireplumber.enable = true;
      };
      blueman.enable = cfg.bluetooth.enable;
      greetd = lib.mkIf (cfg.displayManager == "greetd") {
        enable = true;
        settings.default_session = {
          user = "greeter";
          command = "${pkgs.tuigreet}/bin/tuigreet --time --remember --asterisks --sessions ${sessions}/share/wayland-sessions:${sessions}/share/xsessions";
        };
      };
      displayManager.sddm = lib.mkIf (cfg.displayManager == "sddm") {
        enable = true;
        wayland.enable = anyWayland;
      };
    };
    security.rtkit.enable = lib.mkIf cfg.audio.enable true;
    hardware.bluetooth.enable = cfg.bluetooth.enable;

    programs.dconf.enable = true;
    # greetd/tuigreet and sddm both need PAM to unlock the keyring on login.
    security.pam.services.greetd.enableGnomeKeyring = lib.mkIf (cfg.displayManager == "greetd") true;

    qt = {
      enable = true;
      platformTheme = "gnome";
      style = "adwaita-dark";
    };

    fonts = lib.mkIf cfg.fonts.enable {
      enableDefaultPackages = true;
      packages = with pkgs; [
        noto-fonts
        noto-fonts-color-emoji
        nerd-fonts.jetbrains-mono
      ];
      fontconfig.defaultFonts.monospace = [ "JetBrainsMono Nerd Font" ];
    };

    environment = {
      systemPackages = cfg.extraPackages;
      # Chromium/Electron apps render natively on Wayland instead of XWayland.
      sessionVariables = lib.mkIf anyWayland { NIXOS_OZONE_WL = "1"; };
    };
  };
}
