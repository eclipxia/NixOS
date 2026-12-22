# Documents, notes, mail and PDFs.
#   myConfig.apps.office.libreoffice.enable = true;
{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.myConfig.apps.office;
  inherit (pkgs.stdenv.hostPlatform) isDarwin;

  apps = {
    libreoffice = {
      description = "LibreOffice (with Canadian English and French spell checking)";
      packages = [
        (if isDarwin then pkgs.libreoffice-bin else pkgs.libreoffice-qt)
        pkgs.hunspellDicts.en_CA
        pkgs.hunspellDicts.fr-any
      ];
    };
    onlyoffice = {
      description = "ONLYOFFICE Desktop Editors (Linux only)";
      packages = [ pkgs.onlyoffice-desktopeditors ];
    };
    obsidian = {
      description = "Obsidian (Markdown notes)";
      packages = [ pkgs.obsidian ];
    };
    thunderbird = {
      description = "Thunderbird (mail and calendar)";
      packages = [ pkgs.thunderbird ];
    };
    okular = {
      description = "Okular (PDF viewer with annotations, Linux only)";
      packages = [ pkgs.kdePackages.okular ];
    };
    xournalpp = {
      description = "Xournal++ (handwritten notes and PDF markup)";
      packages = [ pkgs.xournalpp ];
    };
  };

  enabled = lib.filter (name: cfg.${name}.enable) (lib.attrNames apps);
in
{
  options.myConfig.apps.office =
    lib.mapAttrs (_: app: { enable = lib.mkEnableOption app.description; }) apps
    // {
      microsoftFonts.enable = lib.mkEnableOption "Microsoft's fonts, so Word and PowerPoint files keep their layout";
    };

  config = {
    environment.systemPackages = lib.concatMap (name: apps.${name}.packages) enabled;
    fonts.packages = lib.optionals cfg.microsoftFonts.enable [
      pkgs.corefonts
      pkgs.vista-fonts
    ];
  };
}
