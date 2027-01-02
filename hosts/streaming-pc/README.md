# streaming-pc

A PC for watching things on a TV. It logs in by itself, opens Brave in Sway
and takes an Xbox controller over Bluetooth as its mouse and keyboard.

## Install

1. Turn on the GPU driver, or video may be decoded on the CPU: add
   `myConfig.graphics.<amd|intel|nvidia>.enable = true;` to `system.nix`.
2. On the machine, replace the placeholder:
   `nixos-generate-config --show-hardware-config > hosts/streaming-pc/hardware-configuration.nix`
3. Partition, mount at `/mnt`, then
   `nixos-install --flake .#streaming-pc`
4. Set your password (needed for `sudo`):
   `nixos-enter --root /mnt -c 'passwd eclipxia'`

## Pair the controller (once, with a keyboard)

Super+Return opens a terminal. Hold the controller's pair button, then run
`bluetoothctl` and:

```
scan on
pair <address>
trust <address>
connect <address>
```

`trust` lets it reconnect by itself. If the buttons do nothing, run `sudo evtest`
and check that the name matches the one in `controller.nix`.

## In Brave, once

- DRM sites: Widevine is already opted in and downloads on the first start.
  Reboot once after that, before using Netflix and the like.
- Proton VPN: click its icon in the toolbar and sign in.

## Controls

| Controller | Does |
|---|---|
| Left stick / right stick | pointer / scroll |
| A / B | click / back |
| X / Y | play or pause / fullscreen |
| LB / RB | previous / next tab |
| LT / RT | volume down / up |
| D-pad | arrow keys |
| View / Menu | address bar / Enter |
| Xbox button | on-screen keyboard |
| Press left / right stick | middle click / close tab |
| View + Menu | power off |

Netflix, Disney+ and Prime Video play on Linux, but usually at 720p or less.
