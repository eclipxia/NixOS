# Neovim through nvf (works on NixOS and nix-darwin, no home-manager).
#   myConfig.apps.editors.neovim.enable = true;
#   myConfig.apps.editors.neovim.languages.{nix,web,csharp,java,sql}.enable = true;
#   myConfig.apps.editors.neovim.languages.sql.dialect = "postgres"; # default "tsql"
{ config, lib, ... }:
{
  imports = [
    ./core.nix
    ./behavior.nix
    ./new-file.nix
    ./languages
  ];

  options.myConfig.apps.editors.neovim.enable = lib.mkEnableOption "Neovim (nvf)";

  config = lib.mkIf config.myConfig.apps.editors.neovim.enable {
    programs.nvf.enable = true;
    environment.variables.EDITOR = "nvim";
  };
}
