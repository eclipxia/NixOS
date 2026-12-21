{ ... }:
{
  imports = [ ./hardware-configuration.nix ];

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  myConfig = {
    apps.editors.neovim = {
      enable = true;
      languages = {
        nix.enable = true;
        web.enable = true;
        csharp.enable = true;
        java.enable = true;
        sql.enable = true;
        python.enable = true;
        c.enable = true;
        rust.enable = true;
        tex.enable = true;
      };
    };
    apps.webBrowsers.firefox.enable = true;
    # desktops.hyprland.enable = true;
    # graphics.amd.enable = true;
  };

  system.stateVersion = "26.11"; # set once at install, never bump
}
