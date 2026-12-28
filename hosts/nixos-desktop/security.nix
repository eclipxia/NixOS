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
    };

    apparmor = {
      enable = true;
      mode = "complain"; # learn first, then "enforce"
      apps.qbittorrent = {
        # Internet-facing and fed untrusted data, so worth confining. Complain
        # mode only logs: check `journalctl -k | grep apparmor`, add what it
        # needs, then set state = "enforce" here.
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
      };
    };

    secrets.enable = true; # agenix; encrypted files in ./secrets, see secrets/secrets.nix
  };
}
