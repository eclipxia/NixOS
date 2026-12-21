# JetBrains IDEs, one switch each. JetBrains ships Community and Pro as one
# build per IDE: it runs as the free edition (where there is one) until a
# licence is entered. All of them are unfree.
#   myConfig.apps.editors.jetbrains.rider.enable = true;   # C#
{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.myConfig.apps.editors.jetbrains;

  ides = {
    intellij = {
      package = pkgs.intellij-idea;
      description = "IntelliJ IDEA (Java, Kotlin)";
    };
    rider = {
      package = pkgs.rider;
      description = "Rider (C# and .NET)";
    };
    pycharm = {
      package = pkgs.pycharm;
      description = "PyCharm (Python)";
    };
    webstorm = {
      package = pkgs.webstorm;
      description = "WebStorm (JavaScript, TypeScript)";
    };
    clion = {
      package = pkgs.clion;
      description = "CLion (C, C++)";
    };
    rustrover = {
      package = pkgs.rust-rover;
      description = "RustRover (Rust)";
    };
    goland = {
      package = pkgs.goland;
      description = "GoLand (Go)";
    };
    phpstorm = {
      package = pkgs.phpstorm;
      description = "PhpStorm (PHP)";
    };
    rubymine = {
      package = pkgs.ruby-mine;
      description = "RubyMine (Ruby)";
    };
    datagrip = {
      package = pkgs.datagrip;
      description = "DataGrip (databases, SQL)";
    };
    dataspell = {
      package = pkgs.dataspell;
      description = "DataSpell (data science)";
    };
    aqua = {
      package = pkgs.aqua;
      description = "Aqua (test automation)";
    };
    mps = {
      package = pkgs.mps;
      description = "MPS (language workbench)";
    };
  };

  withPlugins =
    ide: plugins: if plugins == [ ] then ide else pkgs.jetbrains.plugins.addPlugins ide plugins;
in
{
  options.myConfig.apps.editors.jetbrains =
    lib.mapAttrs (_: ide: {
      enable = lib.mkEnableOption ide.description;

      plugins = lib.mkOption {
        type = lib.types.listOf lib.types.package;
        default = [ ];
        example = lib.literalExpression "[ (pkgs.fetchurl { url = \"...\"; hash = \"...\"; }) ]";
        description = ''
          Plugin archives (.zip or .jar derivations, e.g. from pkgs.fetchurl)
          baked into the IDE. Empty keeps the stock IDE, where plugins are
          installed from inside it.
        '';
      };
    }) ides
    // {
      permitInsecure = lib.mkEnableOption ''
        building the enabled IDEs even when nixpkgs marks them insecure. At the
        moment that is Rider and CLion (CVE-2026-111497 and CVE-2026-114938,
        https://github.com/NixOS/nixpkgs/issues/590447); without this, enabling
        them fails to evaluate with nixpkgs' own explanation
      '';
    };

  config = {
    environment.systemPackages = lib.concatLists (
      lib.mapAttrsToList (
        name: ide: lib.optional cfg.${name}.enable (withPlugins ide.package cfg.${name}.plugins)
      ) ides
    );

    # Only the packages that are enabled; names that are not insecure are inert.
    nixpkgs.config.permittedInsecurePackages = lib.optionals cfg.permitInsecure (
      lib.concatLists (
        lib.mapAttrsToList (name: ide: lib.optional cfg.${name}.enable ide.package.name) ides
      )
    );
  };
}
