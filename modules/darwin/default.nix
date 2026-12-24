# nix-darwin-only settings shared by every Mac host.
{ username, pkgs, ... }:
{
  system.primaryUser = username;
  users.users.${username} = {
    home = "/Users/${username}";
    shell = pkgs.zsh;
  };
  programs.zsh.enable = true;

  # Determinate Nix manages the daemon, flakes and nix.conf; nix-darwin's nix.*
  # options (gc, optimise, settings) are unavailable with this off.
  nix.enable = false;

  system.stateVersion = 6;
}
