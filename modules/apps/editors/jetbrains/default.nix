# JetBrains IDEs, one switch each. JetBrains ships Community and Pro as one
# build per IDE: it runs as the free edition (where there is one) until a
# licence is entered. All of them are unfree.
#   myConfig.apps.editors.jetbrains.rider.enable = true;   # C#
{
  config,
  lib,
  options,
  pkgs,
  username,
  ...
}:
let
  cfg = config.myConfig.apps.editors.jetbrains;

  # nixpkgs lags JetBrains' releases by days. IntelliJ is a prebuilt archive, so
  # a newer release is just a new url, hash and build number. Used only while
  # nixpkgs is older than this, and only for the platforms listed; delete once
  # nixpkgs catches up.
  intellijPin = {
    version = "2026.3.2";
    buildNumber = "263.9005.84";
    # Download name suffix and the hash JetBrains publishes next to it.
    files = {
      x86_64-linux = {
        suffix = ".tar.gz";
        hash = "sha256-wZRhZZ3AfsWBy05DuK0YSaQkK9kLV0OVGHdIzB6HkHA=";
      };
      aarch64-darwin = {
        suffix = "-aarch64.dmg";
        hash = "sha256-8K21j8+b8RX41cBmaE206EBYsIQFXo0+cFj9bNonYbo=";
      };
      x86_64-darwin = {
        suffix = ".dmg";
        hash = "sha256-M8BYyxzY/ZNRbYTyEi7cIJfw1gWNrOqUq3Nt6Q6K2aQ=";
      };
    };
  };
  intellijFile = intellijPin.files.${pkgs.stdenv.hostPlatform.system} or null;
  intellij =
    if intellijFile != null && lib.versionOlder pkgs.intellij-idea.version intellijPin.version then
      pkgs.intellij-idea.overrideAttrs (_: {
        inherit (intellijPin) version buildNumber;
        src = pkgs.fetchurl {
          url = "https://download.jetbrains.com/idea/ideaIU-${intellijPin.version}${intellijFile.suffix}";
          inherit (intellijFile) hash;
        };
      })
    else
      pkgs.intellij-idea;

  ides = {
    intellij = {
      package = intellij;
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
    ide: plugins:
    if plugins == [ ] then
      ide
    else
      let
        withIde = pkgs.jetbrains.plugins.addPlugins ide plugins;
      in
      # macOS only: addPlugins rewrites Contents/bin, but the macOS package also
      # has a top-level bin/<ide> launcher that still points at the unpatched
      # IDE, which disallowedReferences rejects.
      if pkgs.stdenv.hostPlatform.isDarwin then
        withIde.overrideAttrs (old: {
          buildPhase = old.buildPhase + ''
            for exe in $out/bin/*; do
              [ -f "$exe" ] && substituteInPlace "$exe" --replace-quiet '${ide}' $out
            done
          '';
        })
      else
        withIde.overrideAttrs (old: {
          # addPlugins patches the whole IDE again. Rider carries a debugger
          # agent for Android devices that links Android's liblog.
          autoPatchelfIgnoreMissingDeps = (old.autoPatchelfIgnoreMissingDeps or [ ]) ++ [ "liblog.so" ];
        });

  # Config dir prefix under ~/.config/JetBrains (<prefix><major>.<minor>).
  configPrefix = {
    intellij = "IntelliJIdea";
    rider = "Rider";
    pycharm = "PyCharm";
    webstorm = "WebStorm";
    clion = "CLion";
    rustrover = "RustRover";
    goland = "GoLand";
    phpstorm = "PhpStorm";
    rubymine = "RubyMine";
    datagrip = "DataGrip";
    dataspell = "DataSpell";
    aqua = "Aqua";
    mps = "MPS";
  };
  isDarwin = options ? launchd;
  home = config.users.users.${username}.home;
  configRoot =
    if isDarwin then "${home}/Library/Application Support/JetBrains" else "${home}/.config/JetBrains";
  configDir =
    name:
    "${configRoot}/${configPrefix.${name}}${
      lib.concatStringsSep "." (lib.take 2 (lib.splitVersion ides.${name}.package.version))
    }";

  # Dracula Void theme id (themeProvider in the plugin's plugin.xml).
  settings = [
    {
      file = "options/laf.xml";
      root = "application";
      component = "LafManager";
      elements = [
        {
          tag = "laf";
          attrs.themeId = "762da0bf-0352-4050-ada0-bf035210507f";
        }
      ];
    }
    {
      file = "options/editor-font.xml";
      root = "application";
      component = "DefaultFont";
      options = {
        FONT_FAMILY = "JetBrains Mono";
        FONT_SIZE = "14";
        FONT_SIZE_2D = "14.0";
      };
    }
    {
      # Visual guide and hard wrap at 80, like textwidth/colorcolumn.
      file = "codestyles/Default.xml";
      root = "code_scheme";
      options.RIGHT_MARGIN = "80";
    }
  ];
  seedSpec = pkgs.writeText "jetbrains-settings.json" (
    builtins.toJSON (
      lib.mapAttrsToList (name: _: {
        dir = configDir name;
        edits = settings;
      }) (lib.filterAttrs (name: _: cfg.${name}.enable) ides)
    )
  );
in
{
  options.myConfig.apps.editors.jetbrains =
    lib.mapAttrs (_: ide: {
      enable = lib.mkEnableOption ide.description;

      plugins = lib.mkOption {
        type = lib.types.listOf lib.types.package;
        default = [ ];
        example = lib.literalExpression "[ (pkgs.fetchzip { url = \"...\"; hash = \"...\"; }) ]";
        description = ''
          Plugins baked into the IDE: unpacked zips (pkgs.fetchzip) or single
          .jar files (pkgs.fetchurl). Empty keeps the stock IDE, where plugins are
          installed from inside it.
        '';
      };
    }) ides
    // {
      springPlugins = lib.mkEnableOption "the Spring plugins in `./spring-plugins.nix` in IntelliJ IDEA";

      commonPlugins = lib.mkOption {
        type = lib.types.listOf lib.types.package;
        default = import ./plugins.nix { inherit pkgs; };
        defaultText = lib.literalMD "free plugins in `./plugins.nix`";
        description = ''
          Plugins added to every enabled IDE (IdeaVim and its extensions, Dracula Void
          theme, Rainbow Brackets Lite, Discord presence, direnv Everywhere), before
          its own `plugins`.
        '';
      };

      seedSettings = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = ''
          At boot, fill in settings that are still unset in each enabled IDE's
          config dir (Dracula Void theme, JetBrains Mono 14, 80 column margin). Values
          already set, including by you in the IDE, are never overwritten.
          Runs at boot on NixOS, at each switch on nix-darwin.
        '';
      };

      ideavimrc = lib.mkOption {
        type = lib.types.nullOr lib.types.path;
        default = null;
        description = ''
          IdeaVim config, linked at ~/.ideavimrc (an existing real file there
          is replaced).
        '';
      };

      permitInsecure = lib.mkEnableOption ''
        building the enabled IDEs even when nixpkgs marks them insecure;
        without this, enabling such an IDE fails to evaluate with nixpkgs' own
        explanation
      '';
    };

  config = lib.mkMerge [
    (lib.optionalAttrs (options ? systemd) {
      systemd.tmpfiles.rules = lib.optional (
        cfg.ideavimrc != null
      ) "L+ ${home}/.ideavimrc - - - - ${cfg.ideavimrc}";

      # The IDE rewrites its settings while it runs, so this goes at boot, before
      # login. After a rebuild, close the IDE and run
      # `sudo systemctl restart jetbrains-settings`.
      systemd.services.jetbrains-settings = lib.mkIf cfg.seedSettings {
        description = "Seed unset JetBrains IDE settings";
        wantedBy = [ "multi-user.target" ];
        restartTriggers = [ seedSpec ];
        serviceConfig = {
          Type = "oneshot";
          RemainAfterExit = true;
          User = username;
          ExecStart = "${pkgs.python3}/bin/python3 -I ${./seed-settings.py} ${seedSpec}";
        };
      };
    })
    # nix-darwin has no systemd: link and seed from the activation script (root),
    # seeding as the user. Seeding only fills unset values, so it is safe to run
    # on every switch, but close the IDE first or it overwrites them on exit.
    (lib.optionalAttrs isDarwin {
      system.activationScripts.postActivation.text = ''
        ${lib.optionalString (cfg.ideavimrc != null) ''
          ln -sfn ${cfg.ideavimrc} "${home}/.ideavimrc"
          chown -h ${username} "${home}/.ideavimrc"
        ''}
        ${lib.optionalString cfg.seedSettings ''
          /usr/bin/sudo -u ${username} ${pkgs.python3}/bin/python3 -I ${./seed-settings.py} ${seedSpec} || true
        ''}
      '';
    })
    {
      environment.systemPackages = lib.concatLists (
        lib.mapAttrsToList (
          name: ide:
          lib.optional cfg.${name}.enable (
            withPlugins ide.package (
              cfg.commonPlugins
              ++ lib.optionals (name == "intellij" && cfg.springPlugins) (
                import ./spring-plugins.nix { inherit pkgs; }
              )
              ++ cfg.${name}.plugins
            )
          )
        ) ides
      );

      # Only the packages that are enabled; names that are not insecure are inert.
      nixpkgs.config.permittedInsecurePackages = lib.optionals cfg.permitInsecure (
        lib.concatLists (
          lib.mapAttrsToList (name: ide: lib.optional cfg.${name}.enable ide.package.name) ides
        )
      );
    }
  ];
}
