# Bring your own kernel package set.
{ config, lib, ... }:
let
  cfg = config.myConfig.kernel;
in
{
  options.myConfig.kernel.custom = lib.mkOption {
    type = lib.types.nullOr lib.types.raw;
    default = null;
    example = lib.literalExpression "pkgs.linuxPackagesFor (pkgs.linux_6_12.override { ... })";
    description = "Kernel package set for variant = \"custom\".";
  };

  config = {
    myConfig.kernel.variants.custom = {
      description = "the package set in myConfig.kernel.custom";
      package = cfg.custom;
    };

    assertions = lib.optional (cfg.variant == "custom") {
      assertion = cfg.custom != null;
      message = "myConfig.kernel.variant = \"custom\" needs myConfig.kernel.custom.";
    };
  };
}
