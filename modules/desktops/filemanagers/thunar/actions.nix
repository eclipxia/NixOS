# Right-click custom actions, written system-wide to /etc/xdg/Thunar/uca.xml.
{ config, lib, ... }:
let
  fm = config.myConfig.desktops.filemanagers;
  cfg = fm.thunar;

  action =
    {
      name,
      description,
      command,
      patterns ? "*",
      directories ? false,
      all ? !directories,
    }:
    ''
      <action>
        <icon>utilities-terminal</icon>
        <name>${name}</name>
        <unique-id>${builtins.hashString "sha256" name}</unique-id>
        <command>${command}</command>
        <description>${description}</description>
        <patterns>${patterns}</patterns>
        ${lib.optionalString directories "<directories/>"}
        ${lib.optionalString all "<audio-files/><image-files/><other-files/><text-files/><video-files/>"}
      </action>
    '';
in
{
  config = lib.mkIf cfg.enable {
    environment.etc."xdg/Thunar/uca.xml".text = ''
      <?xml version="1.0" encoding="UTF-8"?>
      <actions>
      ${lib.optionalString (fm.terminal != null) (action {
        name = "Open Terminal Here";
        description = "Open a terminal in this folder";
        command = "${fm.terminal} --working-directory %f";
        directories = true;
      })}
      ${lib.concatMapStrings action cfg.customActions}
      </actions>
    '';
  };
}
