# Boot loader. NixOS only.
#   myConfig.boot.loader = "systemd-boot";
{ config, lib, ... }:
let
  cfg = config.myConfig.boot;
  bios = cfg.biosDevice != null;
in
{
  options.myConfig.boot = {
    loader = lib.mkOption {
      type = lib.types.nullOr (
        lib.types.enum [
          "systemd-boot"
          "grub"
          "limine"
        ]
      );
      default = null;
      description = "Boot loader to install. null leaves boot.loader to the host.";
    };

    biosDevice = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      example = "/dev/sda";
      description = "Disk to install to on a legacy BIOS machine (grub and limine). null means UEFI.";
    };

    configurationLimit = lib.mkOption {
      type = lib.types.nullOr lib.types.ints.positive;
      default = null;
      example = 10;
      description = "How many generations the boot menu keeps. null keeps the loader's default.";
    };

    timeout = lib.mkOption {
      type = lib.types.ints.unsigned;
      default = 5;
      description = "Seconds the menu waits before booting the newest generation.";
    };

    osProber = lib.mkEnableOption "listing other operating systems, such as Windows, in the grub menu";
  };

  config = lib.mkIf (cfg.loader != null) (
    lib.mkMerge [
      {
        assertions = [
          {
            assertion = !(cfg.loader == "systemd-boot" && bios);
            message = "systemd-boot is UEFI only; use grub or limine with myConfig.boot.biosDevice.";
          }
          {
            assertion = cfg.osProber -> cfg.loader == "grub";
            message = "myConfig.boot.osProber only works with grub.";
          }
        ];

        boot.loader = {
          inherit (cfg) timeout;
          efi.canTouchEfiVariables = !bios;
        };
      }

      (lib.mkIf (cfg.loader == "systemd-boot") {
        boot.loader.systemd-boot = {
          enable = true;
          inherit (cfg) configurationLimit;
        };
      })

      (lib.mkIf (cfg.loader == "grub") {
        boot.loader.grub = {
          enable = true;
          device = if bios then cfg.biosDevice else "nodev";
          efiSupport = !bios;
          useOSProber = cfg.osProber;
          configurationLimit = lib.mkIf (cfg.configurationLimit != null) cfg.configurationLimit;
        };
      })

      (lib.mkIf (cfg.loader == "limine") {
        boot.loader.limine = {
          enable = true;
          efiSupport = !bios;
          biosSupport = bios;
          biosDevice = lib.mkIf bios cfg.biosDevice;
          maxGenerations = cfg.configurationLimit;
        };
      })
    ]
  );
}
