# Several JDKs side by side. Only the default one is on PATH (two JDKs in one
# profile would fight over bin/java); every selected JDK is linked at a stable
# path, /etc/jdks/<version>, for IDEs, Gradle toolchains and per-project
# JAVA_HOME overrides.
{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.myConfig.dev.java;
  jdks = {
    "8" = pkgs.jdk8;
    "11" = pkgs.jdk11;
    "17" = pkgs.jdk17;
    "21" = pkgs.jdk21;
    "25" = pkgs.jdk25;
  };
  # Newest selected version unless one is chosen.
  newest = lib.last (lib.sort lib.versionOlder cfg.versions);
  default = if cfg.default != null then cfg.default else newest;
in
{
  options.myConfig.dev.java = {
    versions = lib.mkOption {
      type = lib.types.listOf (lib.types.enum (lib.attrNames jdks));
      default = [ ];
      example = [
        "17"
        "21"
      ];
      description = "JDKs to install, each linked at /etc/jdks/<version>.";
    };

    default = lib.mkOption {
      type = lib.types.nullOr (lib.types.enum (lib.attrNames jdks));
      default = null;
      description = ''
        JDK on PATH and in JAVA_HOME. null picks the newest of `versions`.
        Must be one of `versions`.
      '';
    };

    gradle.enable = lib.mkEnableOption "Gradle";
    maven.enable = lib.mkEnableOption "Maven";
  };

  config = lib.mkMerge [
    (lib.mkIf (cfg.versions != [ ]) {
      assertions = [
        {
          assertion = lib.elem default cfg.versions;
          message = "myConfig.dev.java.default (${default}) must be one of myConfig.dev.java.versions (${toString cfg.versions}).";
        }
      ];

      environment = {
        systemPackages = [ jdks.${default} ];
        variables.JAVA_HOME = "/etc/jdks/${default}";
        etc = lib.listToAttrs (
          map (v: {
            name = "jdks/${v}";
            value.source = jdks.${v}.home;
          }) cfg.versions
        );
      };
    })

    {
      environment.systemPackages =
        lib.optional cfg.gradle.enable pkgs.gradle ++ lib.optional cfg.maven.enable pkgs.maven;
    }
  ];
}
