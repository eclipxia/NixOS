# LaTeX via texlab, which also attaches to markdown (math completion).
{ config, lib, ... }:
let
  cfg = config.myConfig.apps.neovim.languages.tex;
in
{
  options.myConfig.apps.neovim.languages.tex.enable = lib.mkEnableOption "LaTeX support in Neovim";

  config = lib.mkIf (config.myConfig.apps.neovim.enable && cfg.enable) {
    programs.nvf.settings.vim = {
      languages.tex.enable = true;
      lsp.servers.texlab.filetypes = [
        "tex"
        "plaintex"
        "bib"
        "markdown"
      ];
    };
  };
}
