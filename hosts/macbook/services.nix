# Background services; see modules/services.
{
  myConfig.services = {
    tailscale.enable = true;
    # Remote Login (sshd), so the desktop can run `rebuild-mac` over Tailscale.
    openssh.enable = true;
  };
}
