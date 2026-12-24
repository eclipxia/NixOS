# devenv (https://devenv.sh) with direnv, so a project's devenv.nix loads on `cd`.
#   myConfig.dev.devenv.enable = true;
{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.myConfig.dev.devenv;
in
{
  options.myConfig.dev.devenv.enable = lib.mkEnableOption "devenv, direnv and nix-direnv";

  config = lib.mkIf cfg.enable {
    environment.systemPackages = [ pkgs.devenv ];
    programs.direnv = {
      enable = true;
      nix-direnv.enable = true;
    };
  };
}
