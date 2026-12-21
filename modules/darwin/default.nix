# nix-darwin-only settings shared by every Mac host.
{ username, pkgs, ... }:
{
  system.primaryUser = username;
  users.users.${username} = {
    home = "/Users/${username}";
    shell = pkgs.zsh;
  };
  programs.zsh.enable = true;

  nix.gc = {
    automatic = true;
    options = "--delete-older-than 14d";
  };
  nix.optimise.automatic = true;

  system.stateVersion = 6;
}
