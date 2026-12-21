# Visual Studio Code, or VSCodium (the same editor without Microsoft's
# telemetry and marketplace).
#   myConfig.apps.editors.vscode.enable = true;
{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.myConfig.apps.editors.vscode;
  base = if cfg.flavor == "vscodium" then pkgs.vscodium else pkgs.vscode;
in
{
  options.myConfig.apps.editors.vscode = {
    enable = lib.mkEnableOption "Visual Studio Code";

    flavor = lib.mkOption {
      type = lib.types.enum [
        "vscode"
        "vscodium"
      ];
      default = "vscode";
      description = "vscode is Microsoft's build (unfree); vscodium is the open build.";
    };

    extensions = lib.mkOption {
      type = lib.types.listOf lib.types.package;
      default = [ ];
      example = lib.literalExpression "with pkgs.vscode-extensions; [ jnoortheen.nix-ide ]";
      description = ''
        Extensions installed declaratively. Empty keeps the stock editor, where
        extensions are installed from inside it.
      '';
    };
  };

  config = lib.mkIf cfg.enable {
    environment.systemPackages = [
      (
        if cfg.extensions == [ ] then
          base
        else
          pkgs.vscode-with-extensions.override {
            vscode = base;
            vscodeExtensions = cfg.extensions;
          }
      )
    ];
  };
}
