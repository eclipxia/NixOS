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
  config = lib.mkIf (fm.anyEnabled && fm.archives) {
    environment.systemPackages = with pkgs; [
      p7zip
      unrar
      zip
      unzip
    ];
  };
}
