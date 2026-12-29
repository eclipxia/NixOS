# Applications: the repo's modules first, then what has none.
{ inputs, pkgs, ... }:
{
  myConfig.apps = {
    editors = {
      neovim = {
        enable = true;
        languages = {
          nix.enable = true;
          web.enable = true;
          csharp.enable = true;
          java.enable = true;
          sql.enable = true;
          python.enable = true;
          c.enable = true;
          rust.enable = true;
          tex.enable = true;
        };
      };

      # Every IDE gets the free plugins in modules/apps/editors/jetbrains/plugins.nix
      # (IdeaVim, Dracula, ...); an IDE also takes extra plugins = [ <derivations> ];
      jetbrains = {
        ideavimrc = ../../modules/apps/editors/jetbrains/ideavimrc; # linked at ~/.ideavimrc
        intellij.enable = true; # Java, Kotlin
        springPlugins = true;
      };
    };

    llm = {
      claude-code.enable = true;
      codex.enable = true;
      opencode.enable = true;
    };

    office = {
      onlyoffice.enable = true;
      obsidian.enable = true;
      microsoftFonts.enable = true;
    };

    # photoshopLayout = false; keeps stock GIMP.
    gimp.enable = true;

    davinci-resolve = {
      enable = true; # NixOS only
    };

    obs = {
      enable = true; # NixOS only
      virtualCamera = true;
      initialConfig = ./obs; # profile, scenes and docks; copied on first launch
      browserDocks = true; # Twitch chat etc.; runs OBS under XWayland
      plugins = {
        obs-pipewire-audio-capture.enable = true; # per-app audio (list in modules/apps/obs)
        obs-vkcapture.enable = true; # game capture; Steam launch option: obs-gamecapture %command%
      };
    };

    # Extensions install on the browser's next start. Firefox: slug = id from
    # addons.mozilla.org; Chromium and Brave: Chrome Web Store ids.
    webBrowsers = {
      firefox = {
        enable = true;
        extensions = {
          proton-pass = "78272b6fa58f4a1abaac99321d503a20@proton.me";
          darkreader = "addon@darkreader.org";
          proton-vpn-firefox-extension = "vpn@proton.ch";
          ublock-origin = "uBlock0@raymondhill.net";
        };
      };
      brave = {
        enable = true;
        nightly.enable = true;
        origin.enable = true;
        extensions = [
          "ghmbeldphafepmbegfdlkpapadhbakde" # Proton Pass
          "eimadpbcbfnmbkopoojfekhnkhdbieeh" # Dark Reader
          "jplgfhpmjnbigmhklmmbgecoobifkmpa" # Proton VPN
        ];
      };
      chromium = {
        enable = true;
        extensions = [
          "ghmbeldphafepmbegfdlkpapadhbakde" # Proton Pass
          "eimadpbcbfnmbkopoojfekhnkhdbieeh" # Dark Reader
          "jplgfhpmjnbigmhklmmbgecoobifkmpa" # Proton VPN
          "ddkjiahejlhfcafbddmgiahcphecmpfh" # uBlock Origin Lite (uBlock Origin is gone from the store)
        ];
      };
    };
  };

  # Links from other programs open in Chromium.
  xdg.mime.defaultApplications = {
    "text/html" = "chromium-browser.desktop";
    "x-scheme-handler/http" = "chromium-browser.desktop";
    "x-scheme-handler/https" = "chromium-browser.desktop";
    "x-scheme-handler/about" = "chromium-browser.desktop";
    "x-scheme-handler/unknown" = "chromium-browser.desktop";
  };

  # These need the system profile for their polkit actions.
  environment.systemPackages = with pkgs; [
    gparted
    showmethekey # keystrokes in a window for streams (Wayland); needs polkit to read the keyboard
  ];

  # Lets `fj auth login` work with my Forgejo server, through the OAuth app
  # Forgejo ships for git-credential-oauth (a public client ID, not a secret).
  environment.etc."fj/client_ids".text = ''
    git.eclipxia.dev a4792ccc-144e-407e-86c9-5e7d8d9c3269
  '';

  myConfig.user.packages = with pkgs; [
    # desktop
    mpv
    vlc
    qbittorrent
    pavucontrol

    # Proton, 2FA, network
    proton-vpn
    protonmail-bridge-gui
    ente-auth
    trayscale

    # development
    bruno
    gh
    forgejo-cli # fj, for Forgejo and Codeberg
    lazygit
    delta
    nodejs_22
    go
    rustup
    clang
    python3
    android-tools
    inputs.gradleTUI.packages.${pkgs.stdenv.hostPlatform.system}.default # gradleTui

    # terminal
    btop
    ripgrep
    fd
    rclone
  ];
}
