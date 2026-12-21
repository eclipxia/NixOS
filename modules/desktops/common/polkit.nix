# GUI privilege prompts need an agent running in the session, or they fail silently.
{
  config,
  lib,
  pkgs,
  ...
}:
{
  config = lib.mkIf config.myConfig.desktops.anyEnabled {
    security.polkit.enable = true;
    systemd.user.services.polkit-agent = {
      description = "Polkit authentication agent";
      wantedBy = [ "graphical-session.target" ];
      wants = [ "graphical-session.target" ];
      after = [ "graphical-session.target" ];
      serviceConfig = {
        Type = "simple";
        ExecStart = "${pkgs.polkit_gnome}/libexec/polkit-gnome-authentication-agent-1";
        Restart = "on-failure";
        RestartSec = 1;
      };
    };
  };
}
