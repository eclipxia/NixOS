# AppArmor is NixOS's supported mandatory-access-control layer (SELinux is not).
#
#   myConfig.security.apparmor = {
#     enable = true;
#     mode = "complain";                       # learn first, enforce later
#     readyMade.firefox = { };                 # upstream profile, follows `mode`
#     apps.myapp = {
#       binary = "/run/current-system/sw/bin/myapp";
#       readPaths = [ "/etc/myapp/**" ];
#       writePaths = [ "/var/lib/myapp/**" ];
#       network = true;
#     };
#   };
{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.myConfig.security.apparmor;
  inherit (lib) mkOption types;

  stateType = types.enum [
    "disable"
    "complain"
    "enforce"
  ];
  # null on a profile means "follow the global mode".
  effective = state: if state == null then cfg.mode else state;

  appProfile =
    name: app:
    pkgs.writeText "apparmor-${name}" ''
      include <tunables/global>

      profile ${name} ${app.binary} ${
        lib.optionalString (app.flags != [ ]) "flags=(${lib.concatStringsSep "," app.flags}) "
      }{
        include <abstractions/base>

        ${app.binary} mr,
      ${lib.concatMapStringsSep "\n" (p: "  ${p} r,") app.readPaths}
      ${lib.concatMapStringsSep "\n" (p: "  ${p} rw,") app.writePaths}
      ${lib.concatMapStringsSep "\n" (p: "  ${p} ix,") app.execPaths}
      ${lib.concatMapStringsSep "\n" (c: "  capability ${c},") app.capabilities}
      ${lib.optionalString app.network "  network,"}
      ${lib.concatMapStringsSep "\n" (l: "  ${l}") app.extraRules}
      }
    '';
in
{
  options.myConfig.security.apparmor = {
    enable = lib.mkEnableOption "AppArmor";

    mode = mkOption {
      type = types.enum [
        "complain"
        "enforce"
      ];
      default = "enforce";
      description = ''
        Global mode for every readyMade and apps profile that doesn't set its
        own `state`. Use "complain" to log violations without blocking.
      '';
    };

    killUnconfinedConfinables = mkOption {
      type = types.bool;
      default = false;
      description = "Kill processes that have a profile but run unconfined (started before it loaded).";
    };
    enableCache = mkOption {
      type = types.bool;
      default = true;
      description = "Cache compiled profiles to speed up boot.";
    };
    packages = mkOption {
      type = types.listOf types.package;
      default = [ ];
      description = "Packages that ship profiles under etc/apparmor.d to load.";
    };
    includes = mkOption {
      type = types.attrsOf types.lines;
      default = { };
      description = "Extra include files, keyed by path under /etc/apparmor.d.";
    };

    readyMade = mkOption {
      type = types.attrsOf (
        types.submodule {
          options.state = mkOption {
            type = types.nullOr stateType;
            default = null;
            description = "null follows the global `mode`.";
          };
        }
      );
      default = { };
      example = {
        firefox = { };
        curl.state = "complain";
      };
      description = ''
        Upstream profiles from pkgs.apparmor-profiles, keyed by file name
        (ls $(nix build --print-out-paths nixpkgs#apparmor-profiles)/etc/apparmor.d).
        Upstream targets FHS paths such as /usr/bin/..., so many only match
        software installed at those paths, not NixOS store binaries.
      '';
    };

    apps = mkOption {
      type = types.attrsOf (
        types.submodule {
          options = {
            binary = mkOption {
              type = types.str;
              description = "Absolute path of the executable to confine (a path AppArmor can match, not a /nix/store hash that changes).";
            };
            readPaths = mkOption {
              type = types.listOf types.str;
              default = [ ];
              description = "AppArmor globs it may read, e.g. /etc/myapp/**.";
            };
            writePaths = mkOption {
              type = types.listOf types.str;
              default = [ ];
              description = "AppArmor globs it may read and write.";
            };
            execPaths = mkOption {
              type = types.listOf types.str;
              default = [ ];
              description = "Executables it may run, inheriting the profile (ix).";
            };
            capabilities = mkOption {
              type = types.listOf types.str;
              default = [ ];
              example = [ "net_bind_service" ];
              description = "Linux capabilities it may use.";
            };
            flags = mkOption {
              type = types.listOf types.str;
              default = [ ];
              example = [ "attach_disconnected" ];
              description = "Profile flags.";
            };
            network = mkOption {
              type = types.bool;
              default = false;
              description = "Allow all network access.";
            };
            extraRules = mkOption {
              type = types.listOf types.str;
              default = [ ];
              description = "Raw AppArmor rule lines, each ending in a comma.";
            };
            state = mkOption {
              type = types.nullOr stateType;
              default = null;
              description = "null follows the global `mode`.";
            };
          };
        }
      );
      default = { };
      description = "Profiles generated from a few high-level fields.";
    };

    policies = mkOption {
      type = types.attrsOf (
        types.submodule {
          options = {
            state = mkOption {
              type = stateType;
              default = "enforce";
              description = "Profile mode.";
            };
            path = mkOption {
              type = types.path;
              description = "Profile file.";
            };
          };
        }
      );
      default = { };
      description = "Hand-written profiles, keyed by name.";
    };
  };

  config = lib.mkIf cfg.enable {
    security.apparmor = {
      enable = true;
      inherit (cfg)
        killUnconfinedConfinables
        enableCache
        packages
        includes
        ;
      policies =
        cfg.policies
        // lib.mapAttrs (name: p: {
          state = effective p.state;
          path = "${pkgs.apparmor-profiles}/etc/apparmor.d/${name}";
        }) cfg.readyMade
        // lib.mapAttrs (name: app: {
          state = effective app.state;
          path = appProfile name app;
        }) cfg.apps;
    };
  };
}
