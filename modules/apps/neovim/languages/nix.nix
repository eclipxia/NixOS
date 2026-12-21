{ config, lib, ... }:
let
  cfg = config.myConfig.apps.neovim.languages.nix;
in
{
  options.myConfig.apps.neovim.languages.nix.enable = lib.mkEnableOption "Nix support in Neovim";

  config = lib.mkIf (config.myConfig.apps.neovim.enable && cfg.enable) {
    programs.nvf.settings.vim.languages.nix = {
      enable = true;
      lsp.servers = [ "nil" ];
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
