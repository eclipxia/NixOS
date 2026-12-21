# Release candidates: can break, and may not be in the binary cache.
{
  config,
  lib,
  pkgs,
  ...
}:
{
  myConfig.kernel.variants.testing = {
    description = "release candidates (can break)";
    package = pkgs.linuxPackages_testing;
  };

  warnings =
    lib.optional (config.myConfig.kernel.variant == "testing")
      "myConfig.kernel.variant = \"testing\" boots a release candidate; expect breakage and local kernel builds.";
}
