{ pkgs, ... }:
{
  myConfig.kernel.variants.lts = {
    description = "long-term-support kernel (pkgs.linuxPackages)";
    package = pkgs.linuxPackages;
  };
}
