# Picks the selected entry from the registry in variants/. Per-kernel extras
# (assertions, warnings) live in each variants/<name>.nix, gated on the name.
{ config, lib, ... }:
let
  cfg = config.myConfig.kernel;
  known = lib.attrNames cfg.variants;
  selected = cfg.variants.${cfg.variant} or null;
in
{
  assertions = [
    {
      assertion = selected != null;
      message = "myConfig.kernel.variant = \"${cfg.variant}\" is not a kernel. Choose one of: ${lib.concatStringsSep ", " known}.";
    }
  ];

  # mkDefault so a host can still override boot.kernelPackages directly.
  boot.kernelPackages = lib.mkIf (selected != null && selected.package != null) (
    lib.mkDefault selected.package
  );

  hardware.enableRedistributableFirmware = lib.mkIf (
    cfg.redistributableFirmware != null
  ) cfg.redistributableFirmware;
}
