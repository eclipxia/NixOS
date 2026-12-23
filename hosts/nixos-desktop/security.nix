{ username, ... }:
{
  # Show a * for each character typed at the sudo password prompt. (The greetd
  # login screen already does, see modules/desktops/common/login.nix.)
  security.sudo.extraConfig = ''
    Defaults pwfeedback
    # Ask once per shell session: the password is remembered for that terminal
    # until its session ends (closing the tab or killing the shell), never
    # shared with other terminals, and forgotten at reboot.
    Defaults timestamp_type=tty
    Defaults timestamp_timeout=-1
  '';

  # Lets this user run nix as itself (substituters, signed-store checks). It does
  # not give root, so sudo still asks for the password.
  nix.settings.trusted-users = [
    "root"
    username
  ];

  myConfig.security = {
    firewall = {
      enable = true;
      profile = "desktop"; # desktop | server | strict
      backend = "nftables"; # nftables | iptables (rules/blockedAddresses/extraInputRules need nftables)
      rejectPackets = false; # reject instead of drop
      allowedTCPPorts = [
        22 # ssh
        53 # dns
        80 # http
        443 # https
        6881 # qBittorrent (match Options > Connection in the app)
      ];
      allowedUDPPorts = [
        53 # dns
        6881 # qBittorrent, DHT and uTP
      ];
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
      enable = true;
      mode = "complain"; # learn first, then "enforce" (module default is "enforce")
      killUnconfinedConfinables = false;
      enableCache = true;
      packages = [ ]; # packages shipping profiles in etc/apparmor.d
      includes = { }; # extra include files, keyed by path under /etc/apparmor.d
      readyMade = { }; # upstream profiles, e.g. { firefox = { }; curl.state = "complain"; }
      apps.qbittorrent = {
        # Internet-facing and fed untrusted data, so worth confining. Complain
        # mode only logs: check `journalctl -k | grep apparmor`, add what it
        # needs, then set state = "enforce".
        binary = "/nix/store/*-qbittorrent*/bin/qbittorrent*";
        network = true;
        readPaths = [
          "/nix/store/**"
          "/etc/**"
          "/proc/**"
          "/sys/**"
          "/run/user/*/**"
          "/tmp/**"
        ];
        writePaths = [
          "@{HOME}/Downloads/**"
          "@{HOME}/.config/qBittorrent/**"
          "@{HOME}/.local/share/qBittorrent/**"
          "@{HOME}/.cache/qBittorrent/**"
          "/run/user/*/**"
          "/tmp/**"
        ];
        state = "complain";
      };
      # other apps, e.g. { myapp = { binary = "/usr/bin/myapp"; readPaths = [ ]; writePaths = [ ]; execPaths = [ ]; capabilities = [ ]; network = false; extraRules = [ ]; }; }
      policies = { }; # hand-written profiles: { name = { path = ./profile; state = "enforce"; }; }
    };

    secrets = {
      enable = true; # agenix; encrypted files in ./secrets, see secrets/secrets.nix
      # identityPaths = [ "/home/eclipxia/.ssh/id_ed25519" ]; # keys that decrypt at boot
      files = { }; # e.g. { wifi.file = ../../secrets/wifi.age; owner = "root"; mode = "0400"; }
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
  };
}
