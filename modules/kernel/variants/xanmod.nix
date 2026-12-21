# XanMod on the long-term-support line.
{ pkgs, ... }:
{
  myConfig.kernel.variants.xanmod = {
    description = "XanMod on the LTS line";
    package = pkgs.linuxPackages_xanmod;
  };
}
