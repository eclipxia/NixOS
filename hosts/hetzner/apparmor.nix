# AppArmor for the Forgejo + Caddy server. Both profiles start in complain mode
# (violations are logged, nothing is blocked) so a missing rule can't take the
# server or its SSH access down. Once a few days of traffic show no new
# ALLOWED/DENIED lines for them, switch `mode` to "enforce":
#   journalctl -k | grep -i 'apparmor="\(ALLOWED\|DENIED\)"'
{
  myConfig.security.apparmor = {
    enable = true;
    mode = "complain";

    apps = {
      forgejo = {
        # The store hash changes with every update, so match any forgejo build.
        binary = "/nix/store/*-forgejo*/bin/forgejo";
        readPaths = [
          "/etc/ssl/**"
          "/etc/resolv.conf"
          "/etc/hosts"
          "/etc/nsswitch.conf"
          "/etc/passwd"
          "/etc/group"
          "/proc/**"
          "/sys/devices/system/cpu/**"
        ];
        writePaths = [
          "/var/lib/forgejo/**"
          "/run/forgejo/**"
          "/tmp/**"
        ];
        # git and friends run as children and inherit this profile.
        execPaths = [
          "/nix/store/*/bin/*"
          "/run/current-system/sw/bin/*"
        ];
        network = true;
        extraRules = [ "/nix/store/** mr," ];
      };

      caddy = {
        binary = "/nix/store/*-caddy-*/bin/caddy";
        readPaths = [
          "/etc/caddy/**"
          "/etc/ssl/**"
          "/etc/resolv.conf"
          "/etc/hosts"
          "/etc/nsswitch.conf"
          "/proc/**"
          "/sys/devices/system/cpu/**"
        ];
        writePaths = [
          "/var/lib/caddy/**"
          "/var/log/caddy/**"
          "/run/caddy/**"
          "/tmp/**"
        ];
        capabilities = [ "net_bind_service" ];
        network = true;
        extraRules = [ "/nix/store/** mr," ];
      };
    };
  };
}
