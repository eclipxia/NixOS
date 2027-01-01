{
  myConfig.apps = {
    editors = {
      neovim = {
        enable = false;
        # theme = "dracula"; # any nvf theme: catppuccin, tokyonight, gruvbox, ...
        languages = {
          nix.enable = false;
          web.enable = false;
          csharp.enable = false;
          java.enable = false;
          sql.enable = false;
          # sql.dialect = "tsql"; # tsql | postgres | mysql | sqlite | ansi
          python.enable = false;
          c.enable = false;
          rust.enable = false;
          tex.enable = false;
        };
      };

      vscode = {
        enable = false;
        # flavor = "vscodium"; # vscode | vscodium
        # extensions = with pkgs.vscode-extensions; [ ];
      };

      # Each IDE also takes plugins = [ <archive derivations> ];
      jetbrains = {
        # Set to true to build an IDE that nixpkgs marks insecure.
        permitInsecure = false;
        # ideavimrc = ../../modules/apps/editors/jetbrains/ideavimrc; # linked at ~/.ideavimrc
        # commonPlugins = [ ]; # replaces the free plugins every IDE gets
        seedSettings = true; # theme and font, only where still unset
        intellij.enable = false; # Java, Kotlin
        springPlugins = false; # Spring plugins for IntelliJ
        rider.enable = false; # C# / .NET
        pycharm.enable = false;
        webstorm.enable = false;
        clion.enable = false;
        rustrover.enable = false;
        goland.enable = false;
        phpstorm.enable = false;
        rubymine.enable = false;
        datagrip.enable = false;
        dataspell.enable = false;
        aqua.enable = false;
        mps.enable = false;
      };
    };

    llm = {
      claude-code.enable = false;
      claude-desktop.enable = false; # x86_64 Linux only
      codex.enable = false;
      chatgpt.enable = false; # desktop app with Codex
      opencode.enable = false;
      opencode-desktop.enable = false;
    };

    office = {
      libreoffice.enable = false;
      onlyoffice.enable = false;
      obsidian.enable = false;
      thunderbird.enable = false;
      okular.enable = false;
      xournalpp.enable = false;
      microsoftFonts.enable = false;
    };

    # photoshopLayout = false; keeps stock GIMP.
    gimp.enable = false;

    davinci-resolve = {
      enable = false; # NixOS only
      # studio = true; # paid version
    };

    obs = {
      enable = false; # NixOS only
      virtualCamera = false;
      browserDocks = false; # Twitch chat etc.; runs OBS under XWayland
      # extraPlugins = [ pkgs.obs-studio-plugins.waveform ]; # needs { pkgs, ... }:
      # plugins.obs-backgroundremoval.enable = true; # list in modules/apps/obs
    };

    webBrowsers = {
      firefox.enable = false;
      # firefox.extensions = { ublock-origin = "uBlock0@raymondhill.net"; }; # slug = id
      brave.enable = false;
      brave.nightly.enable = false;
      brave.origin.enable = false;
      # brave.extensions = [ "eimadpbcbfnmbkopoojfekhnkhdbieeh" ]; # Chrome Web Store ids
      chromium.enable = false;
      # chromium.extensions = [ "ddkjiahejlhfcafbddmgiahcphecmpfh" ];
    };
  };

  # myConfig.user.packages = [ pkgs.ripgrep ]; # needs `{ pkgs, ... }:` at the top
}
