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
  config = lib.mkIf (fm.anyEnabled && fm.filesystems) {
    environment.systemPackages = with pkgs; [
      ntfs3g
      exfatprogs
      dosfstools
    ];
  };
}
