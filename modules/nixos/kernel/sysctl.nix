{ config, ... }:
{
  boot.kernel.sysctl = config.myConfig.kernel.sysctl;
}
