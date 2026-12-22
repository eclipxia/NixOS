# Drives that already hold files: mounted, never formatted. Keep them out of
# disko.nix, which would erase them. nofail: boot even if one is missing.
let
  keep = uuid: {
    device = "/dev/disk/by-uuid/${uuid}";
    fsType = "ext4";
    options = [ "nofail" ];
  };
in
{
  fileSystems."/home/eclipxia/data" = keep "8f7cfc1d-6625-44c9-88b5-bbeb42114fa4";
  fileSystems."/home/eclipxia/games" = keep "8ab506a9-a6c5-4292-acac-1382c9ea0d3b";
}
