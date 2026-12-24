# Cloud drives through rclone; see modules/cloud/default.nix.
#
# Proton Drive has 2FA, and rclone saves the session tokens it gets after login
# in its config file, so the remote is created once by hand instead of through
# agenix (environment variables cannot store those tokens):
#   rclone config     # n) new remote, name "proton", type "protondrive",
#                     # enter username, password and the current 2FA code
# Everything is kept in ~/.config/rclone/rclone.conf, outside the Nix store.
# Then: systemctl --user restart rclone-mount-proton
{ username, ... }:
{
  myConfig.cloud = {
    enable = true;
    remotes.proton = {
      type = "protondrive";
      mount = {
        enable = true;
        automatic = true; # mount at every login
        path = "/home/${username}/Proton";
      };
    };
  };
}
