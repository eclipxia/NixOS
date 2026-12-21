{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.myConfig.gaming;
in
{
  options.myConfig.gaming = {
    mangohud.enable = lib.mkEnableOption "MangoHud (FPS / frametime overlay; `mangohud %command%`)";
    goverlay.enable = lib.mkEnableOption "GOverlay (GUI to configure MangoHud and vkBasalt)";
    protonup.enable = lib.mkEnableOption "ProtonUp-Qt (install and manage Proton-GE / Wine-GE builds)";
  };

  config.environment.systemPackages =
    lib.optional cfg.mangohud.enable pkgs.mangohud
    ++ lib.optional cfg.goverlay.enable pkgs.goverlay
    ++ lib.optional cfg.protonup.enable pkgs.protonup-qt;
}
