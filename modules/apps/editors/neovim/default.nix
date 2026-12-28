# Neovim through nvf (works on NixOS and nix-darwin, no home-manager). The
# editor config itself lives in the neovim-config flake input.
#   myConfig.apps.editors.neovim.enable = true;
#   myConfig.apps.editors.neovim.languages.{nix,web,csharp,java,sql}.enable = true;
#   myConfig.apps.editors.neovim.languages.sql.dialect = "postgres"; # default "tsql"
{
  config,
  inputs,
  lib,
  ...
}:
let
  cfg = config.myConfig.apps.editors.neovim;
in
{
  options.myConfig.apps.editors.neovim = {
    enable = lib.mkEnableOption "Neovim (nvf)";
    languages = lib.mkOption {
      type = lib.types.attrsOf lib.types.attrs;
      default = { };
      description = "Passed to neovim-config's neovimConfig.languages.";
    };
  };

  config = lib.mkIf cfg.enable {
    programs.nvf.enable = true;
    programs.nvf.settings = {
      imports = [ inputs.neovim-config.nvfModules.default ];
      neovimConfig.languages = cfg.languages;
    };
    environment.variables.EDITOR = "nvim";
  };
}
