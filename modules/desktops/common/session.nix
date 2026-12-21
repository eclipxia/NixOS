{ config, lib, ... }:
let
  cfg = config.myConfig.desktops;
in
{
  config = lib.mkIf cfg.anyEnabled {
    environment.systemPackages = cfg.extraPackages;
    # Chromium/Electron apps render natively on Wayland instead of XWayland.
    environment.sessionVariables = lib.mkIf cfg.anyWayland { NIXOS_OZONE_WL = "1"; };
  };
}
