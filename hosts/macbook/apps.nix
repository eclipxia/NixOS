# Applications for the Mac. Same layout as hosts/nixos-desktop/apps.nix, minus
# what has no macOS build or module (OBS module, GIMP, Firefox/Brave/Chromium
# policies, ONLYOFFICE, Claude desktop, VLC, Linux desktop tools).
{ pkgs, ... }:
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

      vscode.enable = false;

      jetbrains = {
        permitInsecure = false;
        ideavimrc = ../../modules/apps/editors/jetbrains/ideavimrc; # linked at ~/.ideavimrc
        intellij.enable = true; # Java, Kotlin
        springPlugins = true;
        rider.enable = false;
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
      claude-code.enable = true;
      codex.enable = true;
      chatgpt.enable = false;
      opencode.enable = true;
      opencode-desktop.enable = false;
    };

    office = {
      libreoffice.enable = false;
      obsidian.enable = true;
      thunderbird.enable = false;
      xournalpp.enable = false;
      microsoftFonts.enable = true;
    };
  };

  # GUI apps: nix-darwin links only system packages into /Applications.
  environment.systemPackages = with pkgs; [
    mpv
    qbittorrent

    proton-vpn
    bruno
  ];

  # Lets `fj auth login` work with my Forgejo server, through the OAuth app
  # Forgejo ships for git-credential-oauth (a public client ID, not a secret).
  environment.etc."fj/client_ids".text = ''
    git.eclipxia.dev a4792ccc-144e-407e-86c9-5e7d8d9c3269
  '';

  myConfig.user.packages = with pkgs; [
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

    btop
    ripgrep
    fd
    rclone
  ];
}
