# Cloud drives through rclone; see modules/cloud/default.nix.
# Log in once with `rclone config`, so no secret lands in the Nix store.
{ username, ... }:
{
  myConfig.cloud = {
    enable = false;
    # mountRoot = "/home/${username}/Cloud"; # parent of every mount
    remotes = {
      # proton = {
      #   type = "protondrive";
      #   # settings = { }; # non-secret backend options
      #   # environmentFile = "/run/agenix/rclone"; # secret ones
      #   mount = {
      #     enable = true;
      #     automatic = true; # mount at every login
      #     path = "/home/${username}/Proton";
      #   };
      #   # sync = {
      #   #   enable = true;
      #   #   localPath = "/home/${username}/Documents";
      #   #   remotePath = "Backup/Documents";
      #   #   mode = "copy"; # copy | sync (also deletes)
      #   #   intervalMinutes = 60;
      #   # };
      # };
    };
  };
}
