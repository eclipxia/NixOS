# Settings many games and Proton need that stock NixOS leaves at kernel defaults.
{ config, lib, ... }:
let
  cfg = config.myConfig.gaming.tweaks;
in
{
  options.myConfig.gaming.tweaks = {
    maxMapCount = lib.mkEnableOption ''
      a high vm.max_map_count (the SteamOS value). Without it some games
      (Hogwarts Legacy, Star Citizen, DayZ, ...) crash on start
    '';
    graphics32 = lib.mkEnableOption "32-bit graphics libraries without Steam (for Wine and Lutris)";
  };

  config = lib.mkMerge [
    (lib.mkIf cfg.maxMapCount { myConfig.kernel.sysctl."vm.max_map_count" = lib.mkDefault 2147483642; })
    (lib.mkIf cfg.graphics32 {
      hardware.graphics = {
        enable = true;
        enable32Bit = true;
      };
    })
  ];
}
