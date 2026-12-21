{
  pkgs ? import <nixpkgs> { },
}:

pkgs.mkShell {
  packages = with pkgs; [
    # Neovim Nix tooling: LSP, formatter, linters
    nil
    nixfmt
    statix
    deadnix
  ];
}
