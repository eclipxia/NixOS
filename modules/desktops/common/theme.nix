# Dark grey and white, dark mode, for GTK (3 and 4, libadwaita included) and Qt.
# There is no home-manager, so the GTK css and the qt5ct/qt6ct config are
# linked into the user's ~/.config at boot with tmpfiles (users can still
# replace them); the dark preference goes in the system dconf profile.
{
  config,
  lib,
  pkgs,
  username,
  ...
}:
let
  cfg = config.myConfig.desktops.theme;
  home = config.users.users.${username}.home;

  # Greys only: the accent is the same light grey rofi uses for its selection.
  c = {
    bg = "#1e1e1e";
    fg = "#ffffff";
    raised = "#272727"; # cards, alternate rows
    button = "#303030";
    border = "#484848";
    dim = "#8a8a8a";
    accent = "#b3b3b3";
    onAccent = "#000000";
  };

  # libadwaita (GTK4) and the Adwaita theme of GTK3 both read these names.
  adwaitaColors = ''
    @define-color accent_color ${c.fg};
    @define-color accent_bg_color ${c.accent};
    @define-color accent_fg_color ${c.onAccent};
    @define-color destructive_color ${c.fg};
    @define-color destructive_bg_color ${c.fg};
    @define-color destructive_fg_color ${c.onAccent};
    @define-color success_color ${c.fg};
    @define-color success_bg_color ${c.accent};
    @define-color success_fg_color ${c.onAccent};
    @define-color warning_color ${c.fg};
    @define-color warning_bg_color ${c.accent};
    @define-color warning_fg_color ${c.onAccent};
    @define-color error_color ${c.fg};
    @define-color error_bg_color ${c.fg};
    @define-color error_fg_color ${c.onAccent};
    @define-color window_bg_color ${c.bg};
    @define-color window_fg_color ${c.fg};
    @define-color view_bg_color ${c.bg};
    @define-color view_fg_color ${c.fg};
    @define-color headerbar_bg_color ${c.bg};
    @define-color headerbar_fg_color ${c.fg};
    @define-color headerbar_border_color ${c.border};
    @define-color headerbar_backdrop_color ${c.bg};
    @define-color headerbar_shade_color ${c.border};
    @define-color card_bg_color ${c.raised};
    @define-color card_fg_color ${c.fg};
    @define-color card_shade_color ${c.border};
    @define-color dialog_bg_color ${c.bg};
    @define-color dialog_fg_color ${c.fg};
    @define-color popover_bg_color ${c.bg};
    @define-color popover_fg_color ${c.fg};
    @define-color popover_shade_color ${c.border};
    @define-color sidebar_bg_color ${c.bg};
    @define-color sidebar_fg_color ${c.fg};
    @define-color sidebar_backdrop_color ${c.bg};
    @define-color sidebar_border_color ${c.border};
    @define-color sidebar_shade_color ${c.border};
    @define-color secondary_sidebar_bg_color ${c.bg};
    @define-color secondary_sidebar_fg_color ${c.fg};
    @define-color secondary_sidebar_backdrop_color ${c.bg};
    @define-color secondary_sidebar_border_color ${c.border};
    @define-color secondary_sidebar_shade_color ${c.border};
    @define-color thumbnail_bg_color ${c.raised};
    @define-color thumbnail_fg_color ${c.fg};
    @define-color shade_color rgba(255, 255, 255, 0.12);
    @define-color scrollbar_outline_color ${c.border};
  '';

  gtk4Css = pkgs.writeText "gtk4.css" adwaitaColors;

  gtk3Css = pkgs.writeText "gtk3.css" (
    adwaitaColors
    + ''
      @define-color theme_bg_color ${c.bg};
      @define-color theme_fg_color ${c.fg};
      @define-color theme_base_color ${c.bg};
      @define-color theme_text_color ${c.fg};
      @define-color theme_selected_bg_color ${c.accent};
      @define-color theme_selected_fg_color ${c.onAccent};
      @define-color theme_unfocused_bg_color ${c.bg};
      @define-color theme_unfocused_fg_color ${c.fg};
      @define-color theme_unfocused_base_color ${c.bg};
      @define-color theme_unfocused_text_color ${c.fg};
      @define-color theme_unfocused_selected_bg_color ${c.accent};
      @define-color theme_unfocused_selected_fg_color ${c.onAccent};
      @define-color insensitive_bg_color ${c.raised};
      @define-color insensitive_fg_color ${c.dim};
      @define-color insensitive_base_color ${c.bg};
      @define-color borders ${c.border};
      @define-color unfocused_borders ${c.border};
      @define-color content_view_bg ${c.bg};
      @define-color link_color ${c.fg};
      @define-color visited_link_color ${c.accent};
      @define-color tooltip_bg_color ${c.bg};
      @define-color tooltip_fg_color ${c.fg};
    ''
  );

  # Qt palette roles, in order: WindowText Button Light Midlight Dark Mid Text
  # BrightText ButtonText Base Window Shadow Highlight HighlightedText Link
  # LinkVisited AlternateBase NoRole ToolTipBase ToolTipText PlaceholderText.
  hex = lib.removePrefix "#";
  argb = color: "#ff${hex color}";
  palette =
    {
      text,
      highlightText,
    }:
    lib.concatStringsSep ", " (
      map argb [
        text
        c.button
        "#4a4a4a"
        "#3a3a3a"
        "#141414"
        "#2a2a2a"
        text
        c.fg
        text
        c.bg
        c.bg
        c.bg
        c.accent
        highlightText
        c.fg
        c.accent
        c.raised
        c.bg
        c.bg
        c.fg
        c.dim
      ]
    );
  qtColors = pkgs.writeText "monochrome.conf" ''
    [ColorScheme]
    active_colors=${
      palette {
        text = c.fg;
        highlightText = c.onAccent;
      }
    }
    inactive_colors=${
      palette {
        text = c.fg;
        highlightText = c.onAccent;
      }
    }
    disabled_colors=${
      palette {
        text = c.dim;
        highlightText = c.dim;
      }
    }
  '';
  qtctConf = pkgs.writeText "qtct.conf" ''
    [Appearance]
    color_scheme_path=${qtColors}
    custom_palette=true
    standard_dialogs=default
    style=Fusion

    [Interface]
    stylesheets=@Invalid()
  '';

  # KDE apps (Dolphin) ignore the qt6ct palette: KStyleManager/KColorScheme take
  # colors from kdeglobals, and the active scheme name from [UiSettings].
  rgb =
    hex:
    let
      h = lib.removePrefix "#" hex;
      part = i: toString (lib.fromHexString (builtins.substring i 2 h));
    in
    "${part 0},${part 2},${part 4}";
  kdeSet =
    {
      bg,
      alt,
      fg,
      inactive ? c.accent,
      disabled ? c.dim,
      deco ? c.accent,
    }:
    {
      BackgroundNormal = rgb bg;
      BackgroundAlternate = rgb alt;
      ForegroundNormal = rgb fg;
      ForegroundInactive = rgb inactive;
      ForegroundDisabled = rgb disabled;
      ForegroundActive = rgb c.fg;
      ForegroundLink = rgb fg;
      ForegroundVisited = rgb inactive;
      ForegroundNegative = rgb fg;
      ForegroundNeutral = rgb fg;
      ForegroundPositive = rgb fg;
      DecorationHover = rgb deco;
      DecorationFocus = rgb deco;
    };
  plain = kdeSet {
    bg = c.bg;
    alt = c.raised;
    fg = c.fg;
  };
  kdeColors = {
    "Colors:View" = plain;
    "Colors:Window" = plain;
    "Colors:Complementary" = plain;
    "Colors:Header" = plain;
    "Colors:Tooltip" = plain;
    "Colors:Button" = kdeSet {
      bg = c.button;
      alt = c.button;
      fg = c.fg;
    };
    "Colors:Selection" = kdeSet {
      bg = c.accent;
      alt = c.accent;
      fg = c.onAccent;
      inactive = c.border;
      disabled = c.border;
      deco = c.fg;
    };
  };
  kdeScheme = pkgs.writeTextDir "share/color-schemes/Monochrome.colors" (
    lib.generators.toINI { } ({ General.Name = "Monochrome"; } // kdeColors)
  );

  dir = path: "d ${home}/.config/${path} 0755 ${username} users -";
  link = path: source: "L+ ${home}/.config/${path} - - - - ${source}";
in
{
  options.myConfig.desktops.theme.monochrome.enable = lib.mkEnableOption ''
    a dark grey and white theme for GTK 3/4 (libadwaita too) and Qt (through
    qt5ct/qt6ct, Fusion style), with dark mode preferred everywhere
  '';

  config = lib.mkIf (config.myConfig.desktops.anyEnabled && cfg.monochrome.enable) {
    # Dark preference for GTK apps, libadwaita, the portal (Firefox, Electron).
    programs.dconf.profiles.user.databases = [
      {
        settings."org/gnome/desktop/interface" = {
          color-scheme = "prefer-dark";
          gtk-theme = "Adwaita-dark";
        };
      }
    ];

    # qt5ct/qt6ct read the files linked below; the style comes from that
    # config, not from QT_STYLE_OVERRIDE. The "qt5ct" setting only installs the
    # tools; one variable can name one plugin, and qt6ct (also what the shipped
    # niri config sets) is the one Qt 6 apps need, so Qt 5 apps stay unthemed.
    qt = {
      platformTheme = lib.mkForce "qt5ct";
      style = lib.mkForce null;
    };
    environment.variables.QT_QPA_PLATFORMTHEME = lib.mkForce "qt6ct";

    environment.systemPackages = [
      pkgs.gnome-themes-extra
      kdeScheme
    ];

    environment.etc."xdg/kdeglobals".text = lib.generators.toINI { } (
      kdeColors // { UiSettings.ColorScheme = "Monochrome"; }
    );

    systemd.tmpfiles.rules = [
      (dir "gtk-3.0")
      (dir "gtk-4.0")
      (dir "qt5ct")
      (dir "qt6ct")
      (link "gtk-3.0/gtk.css" gtk3Css)
      (link "gtk-4.0/gtk.css" gtk4Css)
      (link "qt5ct/qt5ct.conf" qtctConf)
      (link "qt6ct/qt6ct.conf" qtctConf)
    ];
  };
}
