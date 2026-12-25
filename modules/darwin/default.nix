# nix-darwin-only settings shared by every Mac host.
{
  inputs,
  username,
  pkgs,
  ...
}:
{
  imports = [
    ../cloud/darwin.nix
    inputs.fzg.darwinModules.default
  ];

  system.primaryUser = username;
  users.users.${username} = {
    home = "/Users/${username}";
    shell = pkgs.zsh;
  };
  programs.zsh.enable = true;

  # Determinate Nix manages the daemon, flakes and nix.conf; nix-darwin's nix.*
  # options (gc, optimise, settings) are unavailable with this off.
  nix.enable = false;

  # Homebrew itself is installed and pinned by nix-homebrew; casks and brews
  # are declared per host under `homebrew.*`.
  nix-homebrew = {
    enable = true;
    user = username;
    # Adopt an existing /opt/homebrew instead of failing on it.
    autoMigrate = true;
  };
  homebrew.enable = true;

  system.stateVersion = 6;
}
