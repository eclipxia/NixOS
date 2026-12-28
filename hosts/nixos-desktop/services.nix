# Background services; see modules/services.
{
  myConfig.services = {
    tailscale.enable = true;
    openssh.enable = false;
    docker.enable = true;
    kdeconnect.enable = true;
    openrgb.enable = true;
  };

  # Your own services; every option is in modules/services/custom.nix.
  # myConfig.services.custom.hello = {
  #   script = "echo hello";
  #   schedule = "hourly"; # leave out to run all the time
  #   # system = true; # run as root
  # };
}
