{ lib, ... }:
let
  inherit (lib) mkOption types;
in
{
  options.myConfig.kernel = {
    variant = mkOption {
      type = types.str;
      default = "default";
      example = "zen";
      description = ''
        Which kernel to boot. One of the names in `variants` (see
        variants/*.nix): default, lts, latest, zen, xanmod, xanmod-latest,
        testing, pinned, custom.
      '';
    };

    # Each file in variants/ registers itself here.
    variants = mkOption {
      type = types.attrsOf (
        types.submodule {
          options = {
            description = mkOption {
              type = types.str;
              description = "One line shown in error messages.";
            };
            package = mkOption {
              type = types.nullOr types.raw;
              default = null;
              description = "Kernel package set (pkgs.linuxPackages_*). null leaves the NixOS default.";
            };
          };
        }
      );
      default = { };
      internal = true;
      description = "Registry of selectable kernels.";
    };

    params = mkOption {
      type = types.listOf types.str;
      default = [ ];
      example = [
        "quiet"
        "mitigations=off"
      ];
      description = "Extra kernel command-line parameters.";
    };

    blacklist = mkOption {
      type = types.listOf types.str;
      default = [ ];
      example = [ "nouveau" ];
      description = "Kernel modules that must never load.";
    };

    initrdModules = mkOption {
      type = types.listOf types.str;
      default = [ ];
      description = "Modules loaded in the initrd (early boot, e.g. a GPU for a nicer console).";
    };

    loadModules = mkOption {
      type = types.listOf types.str;
      default = [ ];
      description = "Modules loaded at boot after the initrd.";
    };

    extraModulePackages = mkOption {
      type = types.listOf types.package;
      default = [ ];
      example = lib.literalExpression "[ config.boot.kernelPackages.v4l2loopback ]";
      description = "Out-of-tree module packages built against the chosen kernel.";
    };

    sysctl = mkOption {
      type = types.attrsOf (
        types.oneOf [
          types.bool
          types.int
          types.str
        ]
      );
      default = { };
      example."vm.swappiness" = 10;
      description = "sysctl settings.";
    };

    redistributableFirmware = mkOption {
      type = types.nullOr types.bool;
      default = null;
      description = "Include redistributable firmware (Wi-Fi, GPU, Bluetooth blobs). null leaves the NixOS default.";
    };
  };
}
