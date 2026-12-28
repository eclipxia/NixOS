# Background services; see modules/services.
{
  myConfig.services = {
    tailscale.enable = true;
    openssh.enable = true;
    docker.enable = true;
    kdeconnect.enable = true;
    openrgb.enable = true;
  };
}
