{ config, lib, ... }:
let
  cfg = config.myConfig.apps.neovim.languages.rust;
in
{
  options.myConfig.apps.neovim.languages.rust.enable = lib.mkEnableOption "Rust support in Neovim";

  config = lib.mkIf (config.myConfig.apps.neovim.enable && cfg.enable) {
    programs.nvf.settings.vim.languages.rust = {
      enable = true;
      dap.enable = true;
    };
  };
}
