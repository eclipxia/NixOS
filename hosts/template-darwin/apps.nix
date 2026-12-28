# Applications that have a macOS build and a module that works on nix-darwin.
# Left out: GIMP, OBS, Firefox/Brave/Chromium (their modules are NixOS-only),
# ONLYOFFICE, Okular, Claude desktop.
{
  myConfig.apps = {
    editors = {
      neovim = {
        enable = false;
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
        # Rider and CLion are marked insecure in nixpkgs right now (CVEs);
        # enabling them needs permitInsecure = true.
        permitInsecure = false;
        intellij.enable = false; # Java, Kotlin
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
      codex.enable = false;
      chatgpt.enable = false; # desktop app with Codex
      opencode.enable = false;
      opencode-desktop.enable = false;
    };

    office = {
      libreoffice.enable = false;
      obsidian.enable = false;
      thunderbird.enable = false;
      xournalpp.enable = false;
      microsoftFonts.enable = false;
    };
  };

  # Both need `{ pkgs, ... }:` at the top. GUI apps go in the first.
  # environment.systemPackages = with pkgs; [ ];
  # myConfig.user.packages = with pkgs; [ ];
}
