# Neovim through nvf (works on NixOS and nix-darwin, no home-manager). The
# editor config itself lives in the neovim-config flake input.
#   myConfig.apps.editors.neovim.enable = true;
#   myConfig.apps.editors.neovim.languages.{nix,web,csharp,java,sql}.enable = true;
#   myConfig.apps.editors.neovim.languages.sql.dialect = "postgres"; # default "tsql"
#   myConfig.apps.editors.neovim.theme = "catppuccin"; # default "dracula"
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
    theme = lib.mkOption {
      type = lib.types.str;
      default = "dracula";
      example = "catppuccin";
      description = "Neovim colorscheme, by its name in nvf's vim.theme.themes. The background is transparent.";
    };
  };

  config = lib.mkIf cfg.enable {
    programs.nvf.enable = true;
    programs.nvf.settings = {
      imports = [ inputs.neovim-config.nvfModules.default ];
      neovimConfig.languages = cfg.languages;
      # Enabling a theme under `themes` also makes nvf ignore the deprecated
      # vim.theme.name and .transparent that neovim-config still sets.
      vim.theme = {
        default = cfg.theme;
        themes.${cfg.theme} = {
          enable = true;
          setupOpts.transparent = true;
        };
      };
    };
    environment.variables.EDITOR = "nvim";
  };
}
