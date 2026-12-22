# The system disk, partitioned by disko. Installing with it ERASES this disk and
# only this one; it is named by model and serial so sda/sdb swapping can't matter.
{ inputs, ... }:
{
  imports = [ inputs.disko.nixosModules.disko ];

  disko.devices.disk.system = {
    type = "disk";
    device = "/dev/disk/by-id/ata-KINGSTON_SA400S37480G_50026B7283CBA903";
    content = {
      type = "gpt";
      partitions = {
        ESP = {
          size = "1G";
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
            type = "btrfs";
            extraArgs = [ "-f" ];
            subvolumes =
              let
                at = mountpoint: {
                  inherit mountpoint;
                  mountOptions = [
                    "compress=zstd"
                    "noatime"
                  ];
                };
              in
              {
                "/root" = at "/";
                "/home" = at "/home";
                "/nix" = at "/nix";
              };
          };
        };
      };
    };
  };
}
