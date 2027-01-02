# Applications: the repo's modules first, then what has none.
{
  inputs,
  lib,
  pkgs,
  username,
  ...
}:
let
  # Launcher entry for a downloaded jar; `java-jar` is from modules/dev/java.nix.
  jarApp =
    name: desktopName: jar:
    pkgs.makeDesktopItem {
      inherit name desktopName;
      exec = "java-jar /home/${username}/Downloads/${jar}";
      path = "/home/${username}/Downloads";
      icon = "jar-file";
    };
in
{
  myConfig.apps = {
    editors = {
      neovim = {
        enable = true;
        theme = "dracula"; # any nvf theme: catppuccin, tokyonight, gruvbox, ...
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
        rider.enable = true;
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
  }
  # Music files open in Tauon.
  // lib.genAttrs [
    "audio/mpeg"
    "audio/mp3"
    "audio/x-mp3"
    "audio/flac"
    "audio/x-flac"
    "audio/ogg"
    "audio/x-ogg"
    "audio/x-vorbis+ogg"
    "audio/x-opus+ogg"
    "audio/wav"
    "audio/x-wav"
    "audio/m4a"
    "audio/x-m4a"
    "audio/mp4"
    "audio/x-ape"
    "audio/ape"
    "audio/tta"
    "audio/x-tta"
  ] (_: "tauonmb.desktop")
  # Images open in Loupe.
  // lib.genAttrs [
    "image/apng"
    "image/avif"
    "image/bmp"
    "image/gif"
    "image/heic"
    "image/jp2"
    "image/jpeg"
    "image/jxl"
    "image/png"
    "image/qoi"
    "image/svg+xml"
    "image/svg+xml-compressed"
    "image/tiff"
    "image/vnd.microsoft.icon"
    "image/webp"
    "image/x-dds"
    "image/x-exr"
    "image/x-jp2-codestream"
    "image/x-portable-anymap"
    "image/x-portable-bitmap"
    "image/x-portable-graymap"
    "image/x-portable-pixmap"
    "image/x-qoi"
    "image/x-tga"
    "image/x-win-bitmap"
    "image/x-xbitmap"
    "image/x-xpixmap"
  ] (_: "org.gnome.Loupe.desktop");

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
    (jarApp "future-installer" "Future Installer" "Installer.jar")
    (jarApp "rusherhack-installer" "RusherHack Installer" "RusherHackInstaller.jar")

    # desktop
    mpv
    vlc
    # nixpkgs' metadata check looks for "tauon" and fails the build
    (tauon.overrideAttrs { dontCheckPythonMetadata = true; }) # music, local files
    qbittorrent
    loupe # image viewer
    digikam # photo library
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
