# Cloud drives through rclone (Proton Drive, Google Drive, Dropbox, OneDrive,
# S3, ...). rsync cannot talk to these, rclone can; rsync is installed too.
#
#   myConfig.cloud = {
#     enable = true;
#     # mountRoot = "/home/me/Cloud";        # default parent of every mount
#     remotes.proton = {
#       type = "protondrive";
#       settings.username = "me@proton.me";
#       mount = {                            # Linux only
#         enable = true;
#         automatic = true;                  # mount at login; false = start by hand
#         # path = "/mnt/proton";            # default: <mountRoot>/proton
#       };
#       sync = {
#         enable = true;
#         localPath = "/home/me/Documents";
#         remotePath = "Backup/Documents";
#         mode = "copy";                     # or "sync" (mirrors deletions)
#       };
#     };
#   };
#
# Non-secret options go in `settings` and reach rclone as RCLONE_CONFIG_*
# environment variables. Passwords and OAuth tokens never enter the Nix store:
# run `rclone config` once so they land in ~/.config/rclone/rclone.conf, or
# point `environmentFile` at an agenix file of KEY=value lines such as
# RCLONE_CONFIG_PROTON_PASS=<output of `rclone obscure`>.
{
  config,
  lib,
  pkgs,
  username,
  ...
}:
let
  cfg = config.myConfig.cloud;
  home = config.users.users.${username}.home;
in
{
  options.myConfig.cloud = {
    enable = lib.mkEnableOption "rclone cloud drives";

    mountRoot = lib.mkOption {
      type = lib.types.str;
      default = "${home}/Cloud";
      description = "Folder holding every mount; each remote lands in <mountRoot>/<name>.";
    };

    remotes = lib.mkOption {
      default = { };
      description = "rclone remotes, by name. Use the name as `name:path` in rclone.";
      type = lib.types.attrsOf (
        lib.types.submodule (
          { name, ... }:
          {
            options = {
              type = lib.mkOption {
                type = lib.types.str;
                example = "protondrive";
                description = "rclone backend (`rclone help backends`).";
              };
              settings = lib.mkOption {
                type = lib.types.attrsOf lib.types.str;
                default = { };
                description = "Non-secret backend options, e.g. { username = \"me@proton.me\"; }.";
              };
              environmentFile = lib.mkOption {
                type = lib.types.nullOr lib.types.path;
                default = null;
                description = "File of KEY=value lines with secret options, e.g. an agenix path.";
              };

              mount = {
                enable = lib.mkEnableOption "mounting this remote with FUSE (Linux only)";
                automatic = lib.mkOption {
                  type = lib.types.bool;
                  default = true;
                  description = ''
                    Mount at every login and restart if it drops. When false the
                    mount is only defined; start it with
                    `systemctl --user start rclone-mount-${name}` and stop it with `stop`.
                  '';
                };
                path = lib.mkOption {
                  type = lib.types.str;
                  default = "${cfg.mountRoot}/${name}";
                  defaultText = lib.literalExpression ''"''${config.myConfig.cloud.mountRoot}/<name>"'';
                  description = "Where to mount it. Overrides mountRoot for this remote.";
                };
                remotePath = lib.mkOption {
                  type = lib.types.str;
                  default = "";
                  description = "Folder inside the remote to mount; empty is the root.";
                };
                extraArgs = lib.mkOption {
                  type = lib.types.listOf lib.types.str;
                  default = [ ];
                };
              };

              sync = {
                enable = lib.mkEnableOption "periodic sync of one folder";
                localPath = lib.mkOption { type = lib.types.str; };
                remotePath = lib.mkOption {
                  type = lib.types.str;
                  default = "";
                };
                mode = lib.mkOption {
                  type = lib.types.enum [
                    "copy"
                    "sync"
                  ];
                  default = "copy";
                  description = "copy only adds and updates; sync also deletes files missing locally.";
                };
                intervalMinutes = lib.mkOption {
                  type = lib.types.ints.positive;
                  default = 60;
                };
                extraArgs = lib.mkOption {
                  type = lib.types.listOf lib.types.str;
                  default = [ ];
                };
              };
            };
          }
        )
      );
    };

    # Read by linux.nix and darwin.nix.
    envFor = lib.mkOption {
      internal = true;
      readOnly = true;
      description = "RCLONE_CONFIG_* variables that declare every remote.";
      default =
        let
          key = s: lib.toUpper (lib.replaceStrings [ "-" "." ] [ "_" "_" ] s);
          one =
            name: r:
            lib.mapAttrs' (k: v: lib.nameValuePair "RCLONE_CONFIG_${key name}_${key k}" v) (
              { inherit (r) type; } // r.settings
            );
        in
        lib.foldl' (acc: n: acc // one n cfg.remotes.${n}) { } (lib.attrNames cfg.remotes);
    };
  };

  config = lib.mkIf cfg.enable {
    environment = {
      systemPackages = [
        pkgs.rclone
        pkgs.rsync
      ];
      # So `rclone ls proton:` works in a shell as well as in the services.
      variables = cfg.envFor;
    };
  };
}
