# System-wide KDE defaults; users can override in ~/.config.
{ config, lib, ... }:
let
  fm = config.myConfig.desktops.filemanagers;
in
{
  config = lib.mkIf fm.dolphin.enable {
    environment.etc."xdg/kdeglobals".text = lib.generators.toINI { } (
      lib.optionalAttrs (fm.terminal != null) { General.TerminalApplication = fm.terminal; }
    );
    environment.etc."xdg/dolphinrc".text = lib.generators.toINI { } {
      General = {
        ShowFullPath = true;
        RememberOpenedTabs = false;
      };
    };
  };
}
