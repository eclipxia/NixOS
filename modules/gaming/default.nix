# NixOS only. Imported from modules/nixos. Everything is off until a host
# enables it, e.g. myConfig.gaming.launchers.steam.enable = true;
{ lib, ... }:
{
  imports = [
    ./steam.nix
    ./gamemode.nix
    ./gamescope.nix
    ./tools.nix
    ./launchers.nix
    ./controllers.nix
    ./streaming.nix
    ./tweaks.nix
  ];

  options.myConfig.gaming.lanSources = lib.mkOption {
    type = lib.types.listOf lib.types.str;
    default = [
      "10.0.0.0/8"
      "172.16.0.0/12"
      "192.168.0.0/16"
      "fd00::/8"
    ];
    description = ''
      Networks allowed to reach Remote Play, game transfers, dedicated
      servers and game streaming. Applied as rules of the myConfig firewall
      (nothing opens by itself when that firewall is off).
    '';
  };
}
