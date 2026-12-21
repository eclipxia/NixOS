{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.myConfig.desktops;
  sessions = config.services.displayManager.sessionData.desktops;
in
{
  config = lib.mkIf cfg.anyEnabled {
    services.greetd = lib.mkIf (cfg.displayManager == "greetd") {
      enable = true;
      settings.default_session = {
        user = "greeter";
        command = "${pkgs.tuigreet}/bin/tuigreet --time --remember --asterisks --sessions ${sessions}/share/wayland-sessions:${sessions}/share/xsessions";
      };
    };
    services.displayManager.sddm = lib.mkIf (cfg.displayManager == "sddm") {
      enable = true;
      wayland.enable = cfg.anyWayland;
    };
    # Unlock the keyring at login.
    security.pam.services.greetd.enableGnomeKeyring = lib.mkIf (cfg.displayManager == "greetd") true;
  };
}
