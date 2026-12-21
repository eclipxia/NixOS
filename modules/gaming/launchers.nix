{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.myConfig.gaming.launchers;
  prism = cfg.prismlauncher;

  # `~/` is not expanded by the kernel or by makeWrapper, so let the shell do it.
  prismDir =
    if lib.hasPrefix "~/" prism.dataDir then
      "$HOME/${lib.removePrefix "~/" prism.dataDir}"
    else
      prism.dataDir;

  # Prism's `--dir` moves everything it stores: instances (and so every
  # world under <instance>/minecraft/saves), accounts, mods and settings.
  prismPackage =
    if prism.dataDir == null then
      pkgs.prismlauncher
    else
      pkgs.symlinkJoin {
        name = "prismlauncher-custom-dir";
        paths = [ pkgs.prismlauncher ];
        postBuild = ''
          rm $out/bin/prismlauncher
          ln -s ${pkgs.writeShellScript "prismlauncher" ''
            exec ${lib.getExe pkgs.prismlauncher} --dir "${prismDir}" "$@"
          ''} $out/bin/prismlauncher
        '';
        inherit (pkgs.prismlauncher) meta;
      };
in
{
  options.myConfig.gaming.launchers = {
    lutris.enable = lib.mkEnableOption "Lutris (Wine, emulators, non-Steam stores)";
    heroic.enable = lib.mkEnableOption "Heroic (Epic, GOG and Amazon games)";
    bottles.enable = lib.mkEnableOption "Bottles (Wine prefix manager)";
    prismlauncher = {
      enable = lib.mkEnableOption "Prism Launcher (Minecraft)";
      dataDir = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        example = "~/Games/minecraft";
        description = ''
          Where Prism keeps its data, which is where your worlds live:
          `<dataDir>/instances/<instance>/minecraft/saves`. Instances, accounts,
          mods and settings all move with it. `~/` is expanded at launch. null
          keeps Prism's default, ~/.local/share/PrismLauncher.
        '';
      };
    };
  };

  config.environment.systemPackages =
    lib.optional cfg.lutris.enable pkgs.lutris
    ++ lib.optional cfg.heroic.enable pkgs.heroic
    ++ lib.optional cfg.bottles.enable pkgs.bottles
    ++ lib.optional prism.enable prismPackage;
}
