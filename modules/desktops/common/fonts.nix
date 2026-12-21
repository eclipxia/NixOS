{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.myConfig.desktops;
in
{
  config = lib.mkIf (cfg.anyEnabled && cfg.fonts.enable) {
    fonts = {
      enableDefaultPackages = true;
      packages = with pkgs; [
        noto-fonts
        noto-fonts-color-emoji
        nerd-fonts.jetbrains-mono
      ];
      fontconfig.defaultFonts.monospace = [ "JetBrainsMono Nerd Font" ];
    };
  };
}
