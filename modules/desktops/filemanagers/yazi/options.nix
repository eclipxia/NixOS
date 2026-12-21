{ lib, ... }:
let
  inherit (lib) mkOption types;
in
{
  options.myConfig.desktops.filemanagers.yazi = {
    enable = lib.mkEnableOption "yazi (terminal file manager)";
    sortBy = mkOption {
      type = types.enum [
        "natural"
        "alphabetical"
        "mtime"
        "size"
        "extension"
      ];
      default = "natural";
      description = "Default sort order.";
    };
    previewTools = mkOption {
      type = types.bool;
      default = true;
      description = "Install what yazi's previews and search call: ffmpeg, 7z, jq, poppler, fd, ripgrep, fzf, zoxide, imagemagick, chafa.";
    };
    settings = mkOption {
      type = types.attrsOf types.anything;
      default = { };
      description = "Extra yazi.toml settings merged over the defaults.";
    };
    keymap = mkOption {
      type = types.attrsOf types.anything;
      default = { };
      description = "keymap.toml content.";
    };
    theme = mkOption {
      type = types.attrsOf types.anything;
      default = { };
      description = "theme.toml content.";
    };
  };
}
