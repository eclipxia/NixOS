# Sway, logged in automatically, with the browser open (see sway.conf).
{ pkgs, username, ... }:
{
  myConfig.desktops = {
    sway.enable = true;
    bluetooth = {
      enable = true;
      gui = false; # there is no tray to hold the applet
    };
  };

  environment.etc."sway/config".source = ./sway.conf;
  environment.systemPackages = [ pkgs.wvkbd ]; # on-screen keyboard

  # Boot straight into Sway. Logging out lands on the usual greeter.
  services.greetd.settings.initial_session = {
    user = username;
    command = "sway";
  };
}
