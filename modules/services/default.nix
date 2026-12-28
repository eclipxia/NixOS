# Background services that exist on NixOS and nix-darwin; Linux-only ones are
# in ./linux.nix.
#   myConfig.services.tailscale.enable = true;
{ config, lib, ... }:
let
  cfg = config.myConfig.services;
in
{
  options.myConfig.services = {
    tailscale.enable = lib.mkEnableOption "the Tailscale VPN daemon";
    openssh.enable = lib.mkEnableOption "the SSH server (Remote Login on macOS)";
  };

  config = {
    services.tailscale.enable = lib.mkIf cfg.tailscale.enable true;
    services.openssh.enable = lib.mkIf cfg.openssh.enable true;
  };
}
