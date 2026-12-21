{
  config,
  lib,
  pkgs,
  ...
}:
let
  fm = config.myConfig.desktops.filemanagers;
in
{
  config = lib.mkIf (fm.anyEnabled && fm.thumbnails) {
    services.tumbler.enable = true;
    environment.systemPackages = with pkgs; [
      ffmpegthumbnailer
      poppler-utils
      libgsf
    ];
  };
}
