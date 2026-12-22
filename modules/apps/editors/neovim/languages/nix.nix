{ config, lib, ... }:
let
  cfg = config.myConfig.apps.editors.neovim.languages.nix;
in
{
  options.myConfig.apps.editors.neovim.languages.nix.enable =
    lib.mkEnableOption "Nix support in Neovim";

  config = lib.mkIf (config.myConfig.apps.editors.neovim.enable && cfg.enable) {
    programs.nvf.settings.vim.languages.nix = {
      enable = true;
      lsp.servers = [ "nixd" ];
      format.type = [ "nixfmt" ];
      extraDiagnostics = {
        enable = true;
        types = [
          "statix"
          "deadnix"
        ];
      };
    };
  };
}
