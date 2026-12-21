# Each file defines myConfig.apps.editors.neovim.languages.<name>.enable and, when on,
# adds that language's LSP / formatter / linter / debugger to nvf.
{
  imports = [
    ./nix.nix
    ./web.nix
    ./csharp.nix
    ./java.nix
    ./sql.nix
    ./python.nix
    ./c.nix
    ./rust.nix
    ./tex.nix
  ];
}
