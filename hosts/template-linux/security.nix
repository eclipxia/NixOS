{
  myConfig.security = {
    firewall = {
      enable = false;
      profile = "desktop"; # desktop | server | strict
      backend = "nftables"; # nftables | iptables (rules/blockedAddresses/extraInputRules need nftables)
      rejectPackets = false; # reject instead of drop
      allowedTCPPorts = [ ];
      allowedUDPPorts = [ ];
      allowedTCPPortRanges = [ ]; # [ { from = 8000; to = 8100; } ]
      allowedUDPPortRanges = [ ];
      # rules.ssh-lan = { tcp = [ 22 ]; from = [ "192.168.0.0/16" ]; interfaces = [ ]; };
      # interfaces.wg0.allowedUDPPorts = [ 51820 ]; # ports opened on one interface only
      trustedInterfaces = [ ]; # e.g. [ "docker0" ]
      blockedAddresses = [ ];
      extraInputRules = ""; # raw nftables
      extraCommands = ""; # raw iptables
      # allowPing = true; # null follows the profile
      # logRefused = false; # null follows the profile
      checkReversePath = true; # true | false | "strict" | "loose"
    };

    apparmor = {
      enable = false;
      mode = "complain"; # learn first, then "enforce" (module default is "enforce")
      killUnconfinedConfinables = false;
      enableCache = true;
      packages = [ ]; # packages shipping profiles in etc/apparmor.d
      includes = { }; # extra include files, keyed by path under /etc/apparmor.d
      readyMade = { }; # upstream profiles, e.g. { firefox = { }; curl.state = "complain"; }
      apps = { }; # e.g. { myapp = { binary = "/usr/bin/myapp"; readPaths = [ ]; writePaths = [ ]; execPaths = [ ]; capabilities = [ ]; network = false; extraRules = [ ]; }; }
      policies = { }; # hand-written profiles: { name = { path = ./profile; state = "enforce"; }; }
    };

    logs = {
      enable = false;
      maxUse = "1G"; # journald SystemMaxUse
      retention = "1month";
      compress = true;
      forwardToSyslog = false;
      audit = {
        enable = false;
        # rules = [ ]; # auditctl rules, replaces the defaults
        extraRules = [ ];
        backlogLimit = 8192;
      };
    };

    networkMonitoring = {
      enable = false;
      # packages = with pkgs; [ tcpdump nmap iftop nethogs mtr ]; # replaces the defaults
      extraPackages = [ ];
      fail2ban = {
        enable = false;
        maxRetry = 5;
        banTime = "1h";
        ignoreIP = [ ]; # e.g. [ "192.168.0.0/16" ]
        jails = { }; # passed to services.fail2ban.jails
      };
    };

    secrets = {
      enable = false; # agenix; encrypted files in ./secrets, see secrets/secrets.nix
      # identityPaths = [ "/home/me/.ssh/id_ed25519" ]; # keys that decrypt at boot
      files = { }; # e.g. { wifi.file = ../../secrets/wifi.age; owner = "root"; mode = "0400"; }
    };
  };
}
