# launchd user agents behind myConfig.cloud: sync only. Mounting needs macFUSE,
# which is not packaged for nix-darwin, so `mount.enable` is ignored here.
{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.myConfig.cloud;
  script =
    name: r:
    pkgs.writeShellScript "rclone-sync-${name}" ''
      ${lib.optionalString (r.environmentFile != null) ''
        set -a
        . ${lib.escapeShellArg r.environmentFile}
        set +a
      ''}
      exec ${lib.escapeShellArgs (
        [
          (lib.getExe pkgs.rclone)
          r.sync.mode
          r.sync.localPath
          "${name}:${r.sync.remotePath}"
        ]
        ++ r.sync.extraArgs
      )}
    '';
in
{
  config = lib.mkIf cfg.enable {
    launchd.user.agents = lib.mapAttrs' (
      name: r:
      lib.nameValuePair "rclone-sync-${name}" {
        serviceConfig = {
          ProgramArguments = [ "${script name r}" ];
          EnvironmentVariables = cfg.envFor;
          StartInterval = r.sync.intervalMinutes * 60;
          RunAtLoad = true;
        };
      }
    ) (lib.filterAttrs (_: r: r.sync.enable) cfg.remotes);
  };
}
