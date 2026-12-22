# Boot loader. NixOS only.
#   myConfig.boot.loader = "systemd-boot";
{
  config,
  lib,
  pkgs,
  ...
}:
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

    memtest = lib.mkEnableOption "a Memtest86+ menu entry (systemd-boot and grub)";

    systemdBoot = {
      consoleMode = lib.mkOption {
        type = lib.types.enum [
          "0"
          "1"
          "2"
          "5"
          "auto"
          "max"
          "keep"
        ];
        default = "keep";
        description = "Menu resolution: \"max\" for the highest, \"0\" for 80x25, \"keep\" for the firmware's.";
      };
      editor = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Allow editing kernel parameters in the menu. Anyone at the keyboard can get root with it.";
      };
    };

    grub = {
      theme = lib.mkOption {
        type = lib.types.nullOr lib.types.path;
        default = null;
        example = lib.literalExpression "\"\${pkgs.sleek-grub-theme}\"";
        description = "Directory of a GRUB theme (the one holding theme.txt).";
      };
      background = lib.mkOption {
        type = lib.types.nullOr lib.types.path;
        default = null;
        example = lib.literalExpression "./boot.png";
        description = "Menu background image. null keeps NixOS's; a theme covers it.";
      };
      resolution = lib.mkOption {
        type = lib.types.str;
        default = "auto";
        example = "2560x1440";
        description = "Menu resolution on UEFI and BIOS. The firmware has to support it.";
      };
      rememberLast = lib.mkEnableOption "booting the entry that was picked last time";
      extraEntries = lib.mkOption {
        type = lib.types.lines;
        default = "";
        example = ''
          menuentry "Firmware settings" { fwsetup }
        '';
        description = "Extra menu entries, in grub.cfg syntax.";
      };
    };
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
          inherit (cfg.systemdBoot) consoleMode editor;
          memtest86.enable = cfg.memtest;
        };
      })

      (lib.mkIf (cfg.loader == "grub") {
        boot.loader.grub = {
          enable = true;
          device = if bios then cfg.biosDevice else "nodev";
          efiSupport = !bios;
          useOSProber = cfg.osProber;
          configurationLimit = lib.mkIf (cfg.configurationLimit != null) cfg.configurationLimit;
          memtest86.enable = cfg.memtest;
          inherit (cfg.grub) theme extraEntries;
          splashImage = lib.mkIf (cfg.grub.background != null) cfg.grub.background;
          gfxmodeEfi = cfg.grub.resolution;
          gfxmodeBios = cfg.grub.resolution;
          default = lib.mkIf cfg.grub.rememberLast "saved";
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
