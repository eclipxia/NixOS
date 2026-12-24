# Homebrew packages, declared. Installed on every switch; nothing is removed
# (onActivation.cleanup = "none"), so set it to "uninstall" or "zap" once this
# list is the whole truth. Only what nix does not already provide is listed
# (see apps.nix, dev.nix and the myConfig modules for the rest).
{
  homebrew = {
    onActivation = {
      autoUpdate = false;
      upgrade = false;
      cleanup = "none";
    };

    taps = [
      "asmvik/formulae"
      "cristianoliveira/tap"
      "felixkratz/formulae"
      "kpagacz/elv"
      "nikitabobko/tap"
    ];

    brews = [
      "brightness"
      "cloudflared"
      "cristianoliveira/tap/aerospace-scratchpad"
      "fastfetch"
      "felixkratz/formulae/sketchybar"
      "gcc"
      "gdb"
      "gitui"
      "gnu-tar"
      "ifstat"
      "jdtls"
      "jenv"
      "kpagacz/elv/elv"
      "links"
      "luacheck"
      "luarocks"
      "lynx"
      "macmon"
      "mactop"
      "python-tk@3.13"
      "python@3.12"
      "rust"
      "sdl2_image"
      "sdl2_mixer"
      "sdl2_ttf"
      "sqlcmd"
      "tectonic"
      "tree-sitter"
      "twine"
      "typescript"
      "util-linux"
      "uv"
      "wget"
      "zsh-completions"
    ];

    casks = [
      "aerospace"
      "bitwarden"
      "font-hack-nerd-font"
      "gstreamer-runtime"
      "jordanbaird-ice"
      "kde-connect"
      "keycastr"
      "kiwidesk"
      "libreoffice"
      "monal"
      "orbstack"
      "pycharm"
      "raycast"
      "sol"
      "tailscale-app"
      "vlc"
    ];
  };
}
