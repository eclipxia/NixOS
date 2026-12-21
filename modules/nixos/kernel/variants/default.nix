# One file per kernel. To add one, create variants/<name>.nix that sets
# myConfig.kernel.variants.<name> and list it here.
{
  imports = [
    ./nixos-default.nix
    ./lts.nix
    ./latest.nix
    ./zen.nix
    ./xanmod.nix
    ./xanmod-latest.nix
    ./testing.nix
    ./pinned.nix
    ./custom.nix
  ];
}
