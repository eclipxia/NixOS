# An exact major.minor, e.g. when a driver only builds on one series.
{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.myConfig.kernel;
  attr = "linuxPackages_${lib.replaceStrings [ "." ] [ "_" ] cfg.pinnedVersion}";
in
{
  options.myConfig.kernel.pinnedVersion = lib.mkOption {
    type = lib.types.str;
    default = "6.12";
    example = "6.12";
    description = "major.minor for variant = \"pinned\" (must exist as pkgs.linuxPackages_<major>_<minor>).";
  };

  config = {
    myConfig.kernel.variants.pinned = {
      description = "an exact major.minor from pinnedVersion";
      package = pkgs.${attr} or null;
    };

    assertions = lib.optional (cfg.variant == "pinned") {
      assertion = pkgs ? ${attr};
      message = "myConfig.kernel.pinnedVersion = \"${cfg.pinnedVersion}\": pkgs.${attr} does not exist in this nixpkgs.";
    };
  };
}
