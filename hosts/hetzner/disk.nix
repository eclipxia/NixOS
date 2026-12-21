# Hetzner Cloud CX23 (x86_64) boots legacy BIOS, so GRUB goes on a 1M
# BIOS-boot partition. The ESP is unused today; it keeps the layout bootable if
# the firmware ever changes.
{ inputs, ... }:
{
  imports = [ inputs.disko.nixosModules.disko ];

  disko.devices.disk.main = {
    device = "/dev/sda";
    type = "disk";
    content = {
      type = "gpt";
      partitions = {
        boot = {
          size = "1M";
          type = "EF02";
        };
        ESP = {
          size = "256M";
          type = "EF00";
          content = {
            type = "filesystem";
            format = "vfat";
            mountpoint = "/boot";
            mountOptions = [ "umask=0077" ];
          };
        };
        root = {
          size = "100%";
          content = {
            type = "filesystem";
            format = "ext4";
            mountpoint = "/";
          };
        };
      };
    };
  };

  boot.loader.grub = {
    enable = true;
    efiSupport = false;
  };

  # No swap partition on the stock image; compressed RAM swap is enough here.
  zramSwap.enable = true;
}
