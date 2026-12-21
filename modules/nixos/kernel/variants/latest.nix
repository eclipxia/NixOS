{ pkgs, ... }:
{
  myConfig.kernel.variants.latest = {
    description = "newest stable release";
    package = pkgs.linuxPackages_latest;
  };
}
