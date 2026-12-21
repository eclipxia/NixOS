# Hetzner Cloud CX23 running Forgejo behind Caddy. Installed with nixos-anywhere:
#   nix run github:nix-community/nixos-anywhere -- --flake .#hetzner root@<ip>
{
  imports = [
    ./disk.nix
    ./system.nix
    ./forgejo.nix
    ./apparmor.nix
  ];
}
