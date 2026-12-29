# NixOS only. Imported from modules/nixos. Everything is off until a host
# enables it, e.g. myConfig.social.signal.enable = true;
{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.myConfig.social;
  vcfg = cfg.vesktop;

  pluginNames = import ./vesktop-plugins.nix;

  # On or off unless a host says otherwise; unlisted plugins default to null.
  pluginDefaults =
    lib.genAttrs [
      "AlwaysExpandRoles"
      "BetterFolders"
      "BetterGifPicker"
      "BetterRoleContext"
      "BetterRoleDot"
      "BetterSearch"
      "BetterSessions"
      "BiggerStreamPreview"
      "CallTimer"
      "ClearURLs"
      "CustomRPC"
      "FakeNitro"
      "GifPaste"
      "ImplicitRelationships"
      "MessageLogger"
      "NoProfileThemes"
      "PermissionFreeWill"
      "PermissionsViewer"
      "ShowConnections"
      "ShowHiddenChannels"
      "ShowHiddenThings"
      "VolumeBooster"
    ] (_: true)
    // {
      # Off: it is for Discord Web and dials a standalone arRPC on :1337
      # ("Failed to connect to arRPC"). Vesktop has its own (appSettings.arRPC).
      "WebRichPresence (arRPC)" = false;
    };

  # Only plugins that are not null are touched; the rest stay as Vesktop has them.
  pluginsSet = lib.filterAttrs (_: plugin: plugin.enable != null) vcfg.plugins;
  themesOn = lib.filterAttrs (_: theme: theme.enable) vcfg.themes;

  # Merged (recursively) into ~/.config/vesktop/settings/settings.json.
  managedSettings = lib.recursiveUpdate (
    {
      plugins = lib.mapAttrs (_: plugin: { enabled = plugin.enable; }) pluginsSet;
    }
    // lib.optionalAttrs (vcfg.themes != { }) {
      enabledThemes = map (name: "${name}.theme.css") (lib.attrNames themesOn);
    }
    // lib.optionalAttrs (vcfg.themeLinks != null) { inherit (vcfg) themeLinks; }
    // lib.optionalAttrs (vcfg.quickCss != null) { useQuickCss = true; }
  ) vcfg.settings;
  managedJson = pkgs.writeText "vesktop-managed.json" (builtins.toJSON managedSettings);
  managedAppJson = pkgs.writeText "vesktop-app-managed.json" (builtins.toJSON vcfg.appSettings);

  # Runs before every launch, so the settings are in place before Vesktop
  # reads them (Vesktop rewrites the file when it exits).
  applySettings = pkgs.writeShellScript "vesktop-apply-settings" ''
    dir="''${XDG_CONFIG_HOME:-$HOME/.config}/vesktop"
    file="$dir/settings/settings.json"
    mkdir -p "$dir/settings" "$dir/themes"
    [ -s "$file" ] || echo '{}' > "$file"
    tmp=$(${pkgs.coreutils}/bin/mktemp)
    if ${pkgs.jq}/bin/jq -s '.[0] * .[1]' "$file" ${managedJson} > "$tmp"; then
      ${pkgs.coreutils}/bin/cat "$tmp" > "$file"
    fi
    ${pkgs.coreutils}/bin/rm -f "$tmp"
    # Vesktop's own settings ($dir/settings.json), e.g. arRPC.
    appFile="$dir/settings.json"
    [ -s "$appFile" ] || echo '{}' > "$appFile"
    tmp=$(${pkgs.coreutils}/bin/mktemp)
    if ${pkgs.jq}/bin/jq -s '.[0] * .[1]' "$appFile" ${managedAppJson} > "$tmp"; then
      ${pkgs.coreutils}/bin/cat "$tmp" > "$appFile"
    fi
    ${pkgs.coreutils}/bin/rm -f "$tmp"
    ${lib.concatStrings (
      lib.mapAttrsToList (name: theme: ''
        ln -sf ${theme.source} "$dir/themes/${name}.theme.css"
      '') themesOn
    )}
    ${lib.optionalString (vcfg.quickCss != null) ''
      ${pkgs.coreutils}/bin/install -m644 ${pkgs.writeText "vesktop-quickCss.css" vcfg.quickCss} "$dir/settings/quickCss.css"
    ''}
  '';

  managed =
    pluginsSet != { }
    || vcfg.themes != { }
    || vcfg.themeLinks != null
    || vcfg.quickCss != null
    || vcfg.settings != { }
    || vcfg.appSettings != { };

  vesktop =
    if managed then
      pkgs.symlinkJoin {
        name = "vesktop-managed";
        paths = [ pkgs.vesktop ];
        nativeBuildInputs = [ pkgs.makeWrapper ];
        postBuild = "wrapProgram $out/bin/vesktop --run ${applySettings}";
      }
    else
      pkgs.vesktop;
in
{
  options.myConfig.social = {
    signal.enable = lib.mkEnableOption "Signal";
    telegram.enable = lib.mkEnableOption "Telegram";
    vesktop = {
      enable = lib.mkEnableOption "Vesktop (Discord client with Vencord, Wayland screen sharing with audio)";

      plugins = lib.genAttrs pluginNames (name: {
        enable = lib.mkOption {
          type = lib.types.nullOr lib.types.bool;
          default = pluginDefaults.${name} or null;
          description = "Turn the Vencord plugin ${name} on or off. null leaves it as it is in Vesktop.";
        };
      });

      themes = lib.mkOption {
        type = lib.types.attrsOf (
          lib.types.submodule {
            options = {
              enable = lib.mkOption {
                type = lib.types.bool;
                default = true;
                description = "Enable this theme in Vesktop.";
              };
              source = lib.mkOption {
                type = lib.types.path;
                example = lib.literalExpression "./midnight.theme.css";
                description = "The theme's CSS file.";
              };
            };
          }
        );
        default = { };
        example = lib.literalExpression "{ midnight.source = ./midnight.theme.css; }";
        description = ''
          Local themes, linked into ~/.config/vesktop/themes/<name>.theme.css.
          When any are set, the enabled ones become the full list of enabled
          themes (so a theme turned on by hand in the app is turned off again).
        '';
      };

      themeLinks = lib.mkOption {
        type = lib.types.nullOr (lib.types.listOf lib.types.str);
        default = null;
        example = [ "https://raw.githubusercontent.com/.../theme.css" ];
        description = "Online theme URLs (Vesktop's \"Online Themes\"). null leaves the list alone.";
      };

      quickCss = lib.mkOption {
        type = lib.types.nullOr lib.types.lines;
        default = null;
        description = "Contents of Vesktop's Quick CSS. Overwritten on each launch; null leaves it alone.";
      };

      settings = lib.mkOption {
        type = lib.types.attrs;
        default = { };
        example = lib.literalExpression ''
          {
            plugins.MessageLogger = { enabled = true; ignoreSelf = true; };
            transparent = true;
          }
        '';
        description = ''
          Anything else for settings.json, merged over the existing file
          (objects merge, lists and values are replaced). Use it for a
          plugin's own settings; `plugins.<name>.enable` covers on and off.
        '';
      };

      appSettings = lib.mkOption {
        type = lib.types.attrs;
        default = { };
        example = lib.literalExpression "{ arRPC = true; minimizeToTray = false; }";
        description = ''
          Vesktop's own settings (~/.config/vesktop/settings.json, not Vencord's),
          merged over the existing file on each launch. `arRPC = true` is what
          lets programs and games report Rich Presence through Vesktop.
        '';
      };
    };
    equibop.enable = lib.mkEnableOption "Equibop (Discord client with Equicord)";
  };

  config.environment.systemPackages =
    lib.optional cfg.signal.enable pkgs.signal-desktop
    ++ lib.optional cfg.telegram.enable pkgs.telegram-desktop
    ++ lib.optional vcfg.enable vesktop
    ++ lib.optional cfg.equibop.enable pkgs.equibop;
}
