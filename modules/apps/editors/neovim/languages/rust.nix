{ config, lib, ... }:
let
  cfg = config.myConfig.apps.editors.neovim.languages.rust;
in
{
  options.myConfig.apps.editors.neovim.languages.rust.enable =
    lib.mkEnableOption "Rust support in Neovim";

  config = lib.mkIf (config.myConfig.apps.editors.neovim.enable && cfg.enable) {
    programs.nvf.settings.vim.languages.rust = {
      enable = true;
      dap.enable = true;
    };
  };
}
