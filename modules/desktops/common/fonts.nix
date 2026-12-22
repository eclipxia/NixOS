# System fonts and the defaults fontconfig hands to applications.
#   myConfig.desktops.fonts.families.firaCode.enable = true;
#   myConfig.desktops.fonts.defaults.monospace = "FiraCode Nerd Font";
{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.myConfig.desktops.fonts;

  families = {
    jetbrainsMono = {
      description = "JetBrainsMono Nerd Font, the default monospace (on by default)";
      package = pkgs.nerd-fonts.jetbrains-mono;
    };
    firaCode = {
      description = "FiraCode Nerd Font";
      package = pkgs.nerd-fonts.fira-code;
    };
    cascadiaCode = {
      description = "Cascadia Code (CaskaydiaCove Nerd Font)";
      package = pkgs.nerd-fonts.caskaydia-cove;
    };
    hack = {
      description = "Hack Nerd Font";
      package = pkgs.nerd-fonts.hack;
    };
    iosevka = {
      description = "Iosevka Nerd Font";
      package = pkgs.nerd-fonts.iosevka;
    };
    inter = {
      description = "Inter (interface font)";
      package = pkgs.inter;
    };
    adwaita = {
      description = "Adwaita Sans and Mono (GNOME's fonts)";
      package = pkgs.adwaita-fonts;
    };
    liberation = {
      description = "Liberation (same widths as Arial, Times New Roman and Courier New)";
      package = pkgs.liberation_ttf;
    };
    cjk = {
      description = "Noto Chinese, Japanese and Korean";
      package = pkgs.noto-fonts-cjk-sans;
    };
  };

  default =
    name: value:
    lib.mkOption {
      type = lib.types.str;
      default = value;
      description = "Default ${name} family. Its font has to be installed.";
    };
in
{
  options.myConfig.desktops.fonts = {
    families = lib.mapAttrs (name: font: {
      enable = lib.mkEnableOption font.description // {
        default = name == "jetbrainsMono";
      };
    }) families;

    extraPackages = lib.mkOption {
      type = lib.types.listOf lib.types.package;
      default = [ ];
      example = lib.literalExpression "[ pkgs.nerd-fonts.meslo-lg ]";
      description = "Other fonts to install.";
    };

    defaults = {
      monospace = default "monospace" "JetBrainsMono Nerd Font";
      sansSerif = default "sans-serif" "Noto Sans";
      serif = default "serif" "Noto Serif";
      emoji = default "emoji" "Noto Color Emoji";
    };
  };

  config = lib.mkIf (config.myConfig.desktops.anyEnabled && cfg.enable) {
    fonts = {
      enableDefaultPackages = true;
      packages = [
        pkgs.noto-fonts
        pkgs.noto-fonts-color-emoji
      ]
      ++ map (name: families.${name}.package) (
        lib.filter (name: cfg.families.${name}.enable) (lib.attrNames families)
      )
      ++ cfg.extraPackages;
      fontconfig.defaultFonts = lib.mapAttrs (_: family: [ family ]) cfg.defaults;
    };
  };
}
