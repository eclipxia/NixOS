# nixos-desktop

The desktop PC. One file per area, like [template-linux](../template-linux).

## Disks

| Disk | On install |
|---|---|
| 447 GB Kingston `SA400S37480G` | **erased** by `disko.nix`: 1 GB FAT32 `/boot`, the rest ext4 `/` |
| 932 GB `data`, 466 GB `games` | mounted at `~/data` and `~/games` by `drives.nix`, never formatted |
| anything else | not touched |

## Install

Before you start:

- Push this repo; the installer clones it from GitHub.
- Back up everything on the system disk. Erasing it cannot be undone.
- Turn Secure Boot off and boot the NixOS ISO (minimal is enough) in UEFI mode.

In the installer, connect to the internet (`nmtui` for Wi-Fi), then:

```sh
sudo -i
nix-shell -p git vim
git clone https://github.com/eclipxia/NixOS /tmp/NixOS
cd /tmp/NixOS

# ERASES the system disk; it asks you to confirm
nix --extra-experimental-features "nix-command flakes" \
  build .#nixosConfigurations.nixos-desktop.config.system.build.destroyFormatMount -o /tmp/disko
/tmp/disko/bin/disko-destroy-format-mount

# --no-filesystems: disko.nix and drives.nix already declare them
nixos-generate-config --no-filesystems --show-hardware-config \
  > hosts/nixos-desktop/hardware-configuration.nix
vim hosts/nixos-desktop/graphics.nix     # NVIDIA RTX 4060: set nvidia.enable = true

nixos-install --flake .#nixos-desktop    # asks for a root password at the end
mkdir -p /mnt/home/eclipxia/git
cp -a /tmp/NixOS /mnt/home/eclipxia/git/
nixos-enter --root /mnt -c 'chown -R eclipxia:users /home/eclipxia/git'
reboot
```

## First login

1. Log in as `eclipxia` with the temporary password `Password1`, then run `passwd`.
2. Remove `initialPassword` from `system.nix`.
3. Copy your wallpaper to `~/Pictures/image.png`.
4. Commit `hardware-configuration.nix` and the other edits in `~/git/NixOS`.

## Virtual machines

They are turned off; set `virt-nix.enable = true` to get them back.
`virtualisation.nix` declares them with
[virt-nix](https://github.com/eclipxia/virt-nix), which documents every option. A
rebuild creates the missing ones, powered off; start them from virt-manager.

`nixos-vm` is configured in [../nixos-vm](../nixos-vm): `vm.nix` is its virtual
hardware, `default.nix` the system inside. Log in on its console as `eclipxia`
with the password `nixos` and run `passwd`; SSH (`ssh eclipxia@192.168.122.10`)
takes keys only. Its disk is made once, so later changes to the system are
applied from inside it, after pushing them:

```sh
sudo nixos-rebuild switch --flake github:eclipxia/NixOS#nixos-vm
```

## Rebuild

```sh
sudo nixos-rebuild switch --flake ~/git/NixOS#nixos-desktop
```
