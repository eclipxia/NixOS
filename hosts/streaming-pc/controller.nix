# The Xbox controller as a mouse and keyboard, through makima.
{ pkgs, username, ... }:
{
  environment.systemPackages = [ pkgs.evtest ]; # shows device names and buttons

  services.makima = {
    enable = true;
    user = username;

    # The name has to match what evtest reports for the controller.
    devices."Xbox Wireless Controller" = {
      remap = {
        BTN_SOUTH = [ "BTN_LEFT" ]; # A: click
        BTN_EAST = [
          "KEY_LEFTALT"
          "KEY_LEFT"
        ]; # B: back
        BTN_NORTH = [ "KEY_SPACE" ]; # X: play / pause
        BTN_WEST = [ "KEY_F" ]; # Y: fullscreen on most video sites
        BTN_TL = [
          "KEY_LEFTCTRL"
          "KEY_LEFTSHIFT"
          "KEY_TAB"
        ]; # LB: previous tab
        BTN_TR = [
          "KEY_LEFTCTRL"
          "KEY_TAB"
        ]; # RB: next tab
        ABS_Z = [ "KEY_VOLUMEDOWN" ]; # LT
        ABS_RZ = [ "KEY_VOLUMEUP" ]; # RT
        BTN_SELECT = [
          "KEY_LEFTCTRL"
          "KEY_L"
        ]; # View: address bar
        BTN_START = [ "KEY_ENTER" ]; # Menu
        BTN_MODE = [
          "KEY_LEFTMETA"
          "KEY_K"
        ]; # Xbox button: on-screen keyboard
        BTN_THUMBL = [ "BTN_MIDDLE" ]; # press left stick: open in a new tab
        BTN_THUMBR = [
          "KEY_LEFTCTRL"
          "KEY_W"
        ]; # press right stick: close tab
        BTN_DPAD_UP = [ "KEY_UP" ];
        BTN_DPAD_DOWN = [ "KEY_DOWN" ];
        BTN_DPAD_LEFT = [ "KEY_LEFT" ];
        BTN_DPAD_RIGHT = [ "KEY_RIGHT" ];
        "BTN_SELECT-BTN_START" = [
          "KEY_LEFTMETA"
          "KEY_LEFTSHIFT"
          "KEY_P"
        ]; # View + Menu: power off
      };

      settings = {
        GRAB_DEVICE = true; # the browser sees only what is sent above
        "16_BIT_AXIS" = true; # Xbox stick range
        LSTICK_SENSITIVITY = 10; # lower is faster
        LSTICK_DEADZONE = 25;
        RSTICK_SENSITIVITY = 20;
        RSTICK_DEADZONE = 25;
        INVERT_SCROLL_AXIS = true; # stick down scrolls down
      };
    };
  };
}
