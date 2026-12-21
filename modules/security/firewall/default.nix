{ config, lib, ... }:
let
  cfg = config.myConfig.security.firewall;
  inherit (lib) mkOption types;
  portRange = types.submodule {
    options = {
      from = mkOption { type = types.port; };
      to = mkOption { type = types.port; };
    };
  };
  inherit (cfg) rules;

  braces = xs: "{ ${lib.concatStringsSep ", " xs} }";
  isV6 = lib.hasInfix ":";

  # One nftables accept line per (family, protocol) for a named rule.
  ruleLines =
    _: r:
    let
      iif =
        lib.optionalString (r.interfaces != [ ])
          "iifname ${braces (map (i: ''"${i}"'') r.interfaces)} ";
      protos =
        lib.optional (r.tcp != [ ]) {
          proto = "tcp";
          ports = r.tcp;
        }
        ++ lib.optional (r.udp != [ ]) {
          proto = "udp";
          ports = r.udp;
        };
      sources = family: lib.filter (a: (family == "ip6") == isV6 a) r.from;
      fams =
        if r.from == [ ] then
          [ "" ]
        else
          lib.filter (f: sources (if f == "ip" then "ip" else "ip6") != [ ]) [
            "ip"
            "ip6"
          ];
    in
    lib.concatMap (
      pr:
      map (
        f:
        "${iif}${
          lib.optionalString (f != "") "${f} saddr ${braces (sources f)} "
        }${pr.proto} dport ${braces (map toString pr.ports)} accept"
      ) fams
    ) protos;

  profileDefaults = {
    desktop = {
      allowPing = true;
      logRefused = false;
    };
    server = {
      allowPing = true;
      logRefused = true;
    };
    strict = {
      allowPing = false;
      logRefused = true;
    };
  };
in
{
  options.myConfig.security.firewall = {
    enable = lib.mkEnableOption "the firewall";

    profile = mkOption {
      type = types.enum [
        "desktop"
        "server"
        "strict"
      ];
      default = "desktop";
      description = ''
        Preset for allowPing / logRefused (explicit settings win):
        desktop = ping on, quiet; server = ping on, log refused;
        strict = ping off, log refused.
      '';
    };

    backend = mkOption {
      type = types.enum [
        "nftables"
        "iptables"
      ];
      default = "nftables";
      description = "Firewall backend. `rules`, `blockedAddresses` and `extraInputRules` need nftables.";
    };

    rejectPackets = mkOption {
      type = types.bool;
      default = false;
      description = "Send a reject instead of silently dropping refused packets (faster failures, reveals the host).";
    };

    rules = mkOption {
      type = types.attrsOf (
        types.submodule {
          options = {
            tcp = mkOption {
              type = types.listOf types.port;
              default = [ ];
            };
            udp = mkOption {
              type = types.listOf types.port;
              default = [ ];
            };
            from = mkOption {
              type = types.listOf types.str;
              default = [ ];
              example = [
                "192.168.0.0/16"
                "fd00::/8"
              ];
              description = "Only accept from these IPv4/IPv6 addresses or networks. Empty means anywhere.";
            };
            interfaces = mkOption {
              type = types.listOf types.str;
              default = [ ];
              description = "Only accept on these interfaces. Empty means any.";
            };
          };
        }
      );
      default = { };
      example.ssh-lan = {
        tcp = [ 22 ];
        from = [ "192.168.0.0/16" ];
      };
      description = "Named allow rules, optionally limited by source address and interface (nftables).";
    };

    blockedAddresses = mkOption {
      type = types.listOf types.str;
      default = [ ];
      description = "IPv4/IPv6 addresses or networks dropped before any allow rule (nftables).";
    };

    extraInputRules = mkOption {
      type = types.lines;
      default = "";
      description = "Raw nftables rules appended to the input chain.";
    };

    extraCommands = mkOption {
      type = types.lines;
      default = "";
      description = "Raw iptables commands run when the firewall starts (iptables backend).";
    };
    allowedTCPPorts = mkOption {
      type = types.listOf types.port;
      default = [ ];
      description = "TCP ports opened on every interface.";
    };
    allowedUDPPorts = mkOption {
      type = types.listOf types.port;
      default = [ ];
      description = "UDP ports opened on every interface.";
    };
    allowedTCPPortRanges = mkOption {
      type = types.listOf portRange;
      default = [ ];
      example = [
        {
          from = 8000;
          to = 8100;
        }
      ];
      description = "TCP port ranges opened on every interface.";
    };
    allowedUDPPortRanges = mkOption {
      type = types.listOf portRange;
      default = [ ];
      description = "UDP port ranges opened on every interface.";
    };
    interfaces = mkOption {
      type = types.attrsOf (
        types.submodule {
          options = {
            allowedTCPPorts = mkOption {
              type = types.listOf types.port;
              default = [ ];
            };
            allowedUDPPorts = mkOption {
              type = types.listOf types.port;
              default = [ ];
            };
          };
        }
      );
      default = { };
      example.wg0.allowedUDPPorts = [ 51820 ];
      description = "Ports opened only on the named interface.";
    };
    trustedInterfaces = mkOption {
      type = types.listOf types.str;
      default = [ ];
      description = "Interfaces with all traffic allowed (e.g. a VPN or docker0).";
    };
    allowPing = mkOption {
      type = types.nullOr types.bool;
      default = null;
      description = "Answer ICMP echo requests. null follows `profile`.";
    };
    logRefused = mkOption {
      type = types.nullOr types.bool;
      default = null;
      description = "Log refused connections to the journal. null follows `profile`.";
    };
    checkReversePath = mkOption {
      type = types.either types.bool (
        types.enum [
          "strict"
          "loose"
        ]
      );
      default = true;
      description = "Reverse-path filter; use \"loose\" for some VPNs.";
    };
  };

  config = lib.mkIf cfg.enable {
    assertions = [
      {
        assertion =
          cfg.backend == "nftables"
          || (rules == { } && cfg.blockedAddresses == [ ] && cfg.extraInputRules == "");
        message = "myConfig.security.firewall: rules, blockedAddresses and extraInputRules need backend = \"nftables\".";
      }
    ];

    networking.nftables.enable = cfg.backend == "nftables";

    networking.firewall = {
      enable = true;
      inherit (cfg)
        allowedTCPPorts
        allowedUDPPorts
        allowedTCPPortRanges
        allowedUDPPortRanges
        interfaces
        trustedInterfaces
        checkReversePath
        rejectPackets
        extraCommands
        ;
      allowPing =
        if cfg.allowPing != null then cfg.allowPing else profileDefaults.${cfg.profile}.allowPing;
      logRefusedConnections =
        if cfg.logRefused != null then cfg.logRefused else profileDefaults.${cfg.profile}.logRefused;
      extraInputRules = lib.concatStringsSep "\n" (
        lib.optional (cfg.blockedAddresses != [ ]) (
          lib.concatStringsSep "\n" (
            lib.optional (lib.filter (a: !isV6 a) cfg.blockedAddresses != [ ])
              "ip saddr ${braces (lib.filter (a: !isV6 a) cfg.blockedAddresses)} drop"
            ++ lib.optional (
              lib.filter isV6 cfg.blockedAddresses != [ ]
            ) "ip6 saddr ${braces (lib.filter isV6 cfg.blockedAddresses)} drop"
          )
        )
        ++ lib.concatLists (lib.mapAttrsToList ruleLines rules)
        ++ lib.optional (cfg.extraInputRules != "") cfg.extraInputRules
      );
    };
  };
}
