# Template for a Mac (nix-darwin). Copy this directory, see README.md.
# Every feature below is present but switched off, so this evaluates as-is and
# a typo in an option name fails the build instead of being ignored.
{
  imports = [
    ./shell.nix
    ./dev.nix
    ./apps.nix
    ./services.nix
  ];
}
