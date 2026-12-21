{ config, ... }:
let
  cfg = config.myConfig.kernel;
in
{
  boot = {
    blacklistedKernelModules = cfg.blacklist;
    initrd.kernelModules = cfg.initrdModules;
    kernelModules = cfg.loadModules;
    inherit (cfg) extraModulePackages;
  };
}
