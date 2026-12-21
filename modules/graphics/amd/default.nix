{ config, lib, ... }:
{
  options.myConfig.graphics.amd.enable = lib.mkEnableOption "AMD GPU drivers";

  config = lib.mkIf config.myConfig.graphics.amd.enable {
    hardware.graphics.enable = true;
    services.xserver.videoDrivers = [ "amdgpu" ];
  };
}
