{
  myConfig.security = {
    firewall = {
      enable = false;
      profile = "desktop"; # desktop | server | strict
      allowedTCPPorts = [ ];
      allowedUDPPorts = [ ];
      # rules.ssh-lan = { tcp = [ 22 ]; from = [ "192.168.0.0/16" ]; };
    };

    apparmor = {
      enable = false;
      mode = "complain"; # learn first, then "enforce"
    };

    antivirus = {
      enable = false;
      scan.enable = false;
    };

    logs = {
      enable = false;
      audit.enable = false;
    };

    networkMonitoring = {
      enable = false;
      fail2ban.enable = false;
    };
  };
}
