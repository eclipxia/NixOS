# GIMP, optionally set up like Photoshop with PhotoGIMP (shortcuts, tool
# layout and panels). NixOS only.
#   myConfig.apps.gimp.enable = true;
#
# GIMP rewrites its settings, so PhotoGIMP is copied into the user's config
# directory on first launch instead of being linked from the store. An existing
# directory is never touched: to apply it over one, move
# ~/.config/GIMP/<version> away and start GIMP again.
{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.myConfig.apps.gimp;

  photogimp = pkgs.fetchFromGitHub {
    owner = "Diolinux";
    repo = "PhotoGIMP";
    tag = "3.1";
    hash = "sha256-524lsDRmahWXXP9/cfk2ia+7K6xNFTdoYXO8UUsLP/o=";
  };

  # PhotoGIMP ships its author's monitor DPI; leave that to GIMP to detect.
  settings = pkgs.runCommand "photogimp-settings" { } ''
    cp -r ${photogimp}/.config/GIMP/3.0 $out
    chmod -R u+w $out
    sed -i '/^(monitor-[xy]resolution /d' $out/gimprc
  '';

  seed = pkgs.writeShellScript "photogimp-seed" ''
    export PATH=${lib.makeBinPath [ pkgs.coreutils ]}
    dir="''${GIMP3_DIRECTORY:-''${XDG_CONFIG_HOME:-$HOME/.config}/GIMP/${lib.versions.majorMinor pkgs.gimp.version}}"
    if [ ! -e "$dir" ]; then
      mkdir -p "$(dirname "$dir")"
      cp -r --no-preserve=mode ${settings} "$dir"
    fi
  '';

  gimpPhotoshop = pkgs.symlinkJoin {
    name = "photogimp-${pkgs.gimp.version}";
    paths = [ pkgs.gimp ];
    nativeBuildInputs = [ pkgs.makeWrapper ];
    postBuild = ''
      for bin in $out/bin/gimp $out/bin/gimp-[0-9]*; do
        wrapProgram "$bin" --run ${seed}
      done
    '';
    meta = removeAttrs pkgs.gimp.meta [ "outputsToInstall" ];
  };
in
{
  options.myConfig.apps.gimp = {
    enable = lib.mkEnableOption "GIMP";

    photoshopLayout = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Start GIMP with PhotoGIMP's Photoshop-like shortcuts and layout.";
    };
  };

  config = lib.mkIf cfg.enable {
    environment.systemPackages = [ (if cfg.photoshopLayout then gimpPhotoshop else pkgs.gimp) ];
  };
}
