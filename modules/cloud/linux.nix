# systemd user services behind myConfig.cloud: FUSE mounts and sync timers.
{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.myConfig.cloud;
  rclone = lib.getExe pkgs.rclone;
  withFlag = f: lib.optional (f != null);
  envFile = r: withFlag r.environmentFile r.environmentFile;
  enabled = pick: lib.filterAttrs (_: r: (pick r).enable) cfg.remotes;
  target = name: path: "${name}:${path}";
in
{
  config = lib.mkIf cfg.enable {
    # `allow_other` / `fusermount3` for rclone mount.
    programs.fuse.enable = true;

    systemd.user.services =
      lib.mapAttrs' (
        name: r:
        lib.nameValuePair "rclone-mount-${name}" {
          description = "rclone mount of ${name}";
          wantedBy = lib.optional r.mount.automatic "default.target";
          after = [ "network-online.target" ];
          wants = [ "network-online.target" ];
          environment = cfg.envFor;
          path = [ "/run/wrappers" ];
          serviceConfig = {
            Type = "notify";
            EnvironmentFile = envFile r;
            ExecStartPre = "${pkgs.coreutils}/bin/mkdir -p ${lib.escapeShellArg r.mount.path}";
            ExecStart = lib.escapeShellArgs (
              [
                rclone
                "mount"
                (target name r.mount.remotePath)
                r.mount.path
                "--vfs-cache-mode"
                "full"
              ]
              ++ r.mount.extraArgs
            );
            ExecStop = "/run/wrappers/bin/fusermount3 -u ${lib.escapeShellArg r.mount.path}";
            Restart = "on-failure";
            RestartSec = 10;
          };
        }
      ) (enabled (r: r.mount))
      // lib.mapAttrs' (
        name: r:
        lib.nameValuePair "rclone-sync-${name}" {
          description = "rclone ${r.sync.mode} of ${r.sync.localPath} to ${name}";
          after = [ "network-online.target" ];
          wants = [ "network-online.target" ];
          environment = cfg.envFor;
          serviceConfig = {
            Type = "oneshot";
            EnvironmentFile = envFile r;
            ExecStart = lib.escapeShellArgs (
              [
                rclone
                r.sync.mode
                r.sync.localPath
                (target name r.sync.remotePath)
              ]
              ++ r.sync.extraArgs
            );
          };
        }
      ) (enabled (r: r.sync));

    systemd.user.timers = lib.mapAttrs' (
      name: r:
      lib.nameValuePair "rclone-sync-${name}" {
        wantedBy = [ "timers.target" ];
        timerConfig = {
          OnStartupSec = "5min";
          OnUnitActiveSec = "${toString r.sync.intervalMinutes}min";
        };
      }
    ) (enabled (r: r.sync));
  };
}
