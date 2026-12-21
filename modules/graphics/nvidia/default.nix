{ config, lib, ... }:
{
  options.myConfig.graphics.nvidia.enable = lib.mkEnableOption "NVIDIA GPU drivers";

  config = lib.mkIf config.myConfig.graphics.nvidia.enable {
    hardware.graphics.enable = true;
    services.xserver.videoDrivers = [ "nvidia" ];
    hardware.nvidia = {
      open = true;
      modesetting.enable = true;
    };
  };
}
