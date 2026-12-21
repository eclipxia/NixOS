{ config, ... }:
{
  boot.kernelParams = config.myConfig.kernel.params;
}
