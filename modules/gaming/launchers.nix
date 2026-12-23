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

  instancesPath =
    if prism.instancesDir != null && lib.hasPrefix "~/" prism.instancesDir then
      "$HOME/${lib.removePrefix "~/" prism.instancesDir}"
    else
      prism.instancesDir;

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
            ${lib.optionalString (prism.instancesDir != null) ''
              # Point <dataDir>/instances at the existing instances folder. An
              # empty real folder (Prism makes one on first run) is replaced;
              # a non-empty one is left alone.
              if [ ! -L "${prismDir}/instances" ]; then
                mkdir -p "${prismDir}"
                rmdir "${prismDir}/instances" 2>/dev/null || true
                [ -e "${prismDir}/instances" ] || ln -s "${instancesPath}" "${prismDir}/instances"
              fi
            ''}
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
      instancesDir = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        example = "~/data/minecraft";
        description = ''
          A folder of instances you already have (each with an instance.cfg).
          `<dataDir>/instances` becomes a link to it, so Prism lists them and
          keeps their worlds where they are. Needs dataDir. `~/` is expanded
          at launch. null leaves `<dataDir>/instances` alone.
        '';
      };
    };
  };

  config.assertions = [
    {
      assertion = prism.instancesDir == null || prism.dataDir != null;
      message = "myConfig.gaming.launchers.prismlauncher.instancesDir needs dataDir.";
    }
  ];

  config.environment.systemPackages =
    lib.optional cfg.lutris.enable pkgs.lutris
    ++ lib.optional cfg.heroic.enable pkgs.heroic
    ++ lib.optional cfg.bottles.enable pkgs.bottles
    ++ lib.optional prism.enable prismPackage;
}
