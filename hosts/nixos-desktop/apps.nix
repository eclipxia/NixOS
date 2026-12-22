# Applications for the desktop: the repo's modules first, then what has none.
{ pkgs, ... }:
{
  myConfig = {
    apps = {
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
        jetbrains.intellij.enable = true;
      };

      webBrowsers = {
        firefox.enable = true;
        brave.enable = true;
        chromium.enable = true;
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

      gimp.enable = true;

      obs = {
        enable = true;
        virtualCamera = true;
        plugins.obs-pipewire-audio-capture.enable = true;
      };
    };

    dev = {
      java = {
        versions = [
          "17"
          "21"
          "25"
        ];
        gradle.enable = true;
      };
      csharp.sdks = [
        "8.0"
        "10.0"
      ];
    };

    social = {
      telegram.enable = true;
      vesktop.enable = true;
    };

    gaming = {
      steam.enable = true;
      gamemode.enable = true;
      launchers.prismlauncher.enable = true;
    };
  };

  environment.systemPackages = with pkgs; [
    # desktop
    mpv
    vlc
    qbittorrent
    qutebrowser
    pavucontrol
    gparted

    # Proton, 2FA, network
    proton-vpn
    protonmail-bridge-gui
    ente-auth
    trayscale

    # development
    bruno
    gh
    lazygit
    delta
    nodejs_22
    go
    rustup
    clang
    python3
    android-tools

    # terminal
    btop
    ripgrep
    fd
    rclone
  ];

  programs.kdeconnect.enable = true;
  programs.virt-manager.enable = true;

  services.tailscale.enable = true;
  services.hardware.openrgb.enable = true;

  virtualisation.docker.enable = true;
  virtualisation.libvirtd.enable = true;
}
