# Kernel choice and tuning:
#   myConfig.kernel.variant = "zen";
#   myConfig.kernel.params = [ "quiet" "mitigations=off" ];
# Each selectable kernel is one file in variants/.
{
  imports = [
    ./options.nix
    ./variants
    ./package.nix
    ./params.nix
    ./modules.nix
    ./sysctl.nix
  ];
}
