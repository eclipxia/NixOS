{
  config,
  lib,
  pkgs,
  ...
}:
{
  options.myConfig.graphics.intel.enable = lib.mkEnableOption "Intel GPU drivers";

  config = lib.mkIf config.myConfig.graphics.intel.enable {
    hardware.graphics = {
      enable = true;
      extraPackages = [ pkgs.intel-media-driver ];
    };
  };
}
