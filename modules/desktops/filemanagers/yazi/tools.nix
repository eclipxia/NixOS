{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.myConfig.desktops.filemanagers.yazi;
in
{
  config = lib.mkIf (cfg.enable && cfg.previewTools) {
    environment.systemPackages = with pkgs; [
      ffmpeg
      p7zip
      jq
      poppler-utils
      fd
      ripgrep
      fzf
      zoxide
      imagemagick
      chafa
      file
    ];
  };
}
