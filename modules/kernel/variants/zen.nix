# Zen: desktop-tuned scheduler and patches, on the newest release.
{ pkgs, ... }:
{
  myConfig.kernel.variants.zen = {
    description = "Zen: desktop-tuned, latest release";
    package = pkgs.linuxPackages_zen;
  };
}
