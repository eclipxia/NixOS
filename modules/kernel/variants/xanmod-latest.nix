# XanMod on the newest release.
{ pkgs, ... }:
{
  myConfig.kernel.variants.xanmod-latest = {
    description = "XanMod on the newest release";
    package = pkgs.linuxPackages_xanmod_latest;
  };
}
