{ lib, pkgs, ... }:
let
  inherit (lib) mkOption types;
in
{
  options.myConfig.desktops.printers = {
    enable = lib.mkEnableOption "printing (CUPS)";
    drivers = mkOption {
      type = types.listOf types.package;
      default = with pkgs; [
        gutenprint
        cups-filters
      ];
      example = lib.literalExpression "[ pkgs.hplip pkgs.brlaser ]";
      description = "Printer driver packages.";
    };
    discovery = mkOption {
      type = types.bool;
      default = true;
      description = "Find network printers automatically (Avahi/mDNS). Opens UDP 5353 on the firewall.";
    };
    gui = mkOption {
      type = types.bool;
      default = true;
      description = "Install system-config-printer.";
    };
    scanning = {
      enable = lib.mkEnableOption "scanner support (SANE)";
      backends = mkOption {
        type = types.listOf types.package;
        default = [ ];
        example = lib.literalExpression "[ pkgs.hplipWithPlugin ]";
        description = "Extra SANE backends.";
      };
    };
  };
}
