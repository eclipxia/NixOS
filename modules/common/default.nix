# Shared by NixOS and nix-darwin.
{
  config,
  lib,
  pkgs,
  pkgs-stable,
  ...
}:
{
  imports = [
    ../apps
    ../shell
    ../dev
    ../cloud
    ../services
    ../user
  ];

  nixpkgs.config.allowUnfree = true;

  nixpkgs.overlays = [
    # Unstable's builds with a pnpm that is marked insecure (CVE-2026-151531,
    # CVE-2026-151532). Drop this once unstable evaluates without it.
    (_: _: { inherit (pkgs-stable) vue-language-server; })

    # Unstable's fails to build (nix-fetchers 2.35, a dependency, does not
    # compile). Drop this once unstable's is in cache.nixos.org.
    (_: _: { inherit (pkgs-stable) devenv; })
  ];

  nix.settings = lib.mkIf config.nix.enable {
    experimental-features = [
      "nix-command"
      "flakes"
    ];
    warn-dirty = false;
  };

  environment.systemPackages = with pkgs; [
    statix
    deadnix
    git
    vim
    curl
    nil
    nixfmt
  ];
}
