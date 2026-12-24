# Runs inside the NixOS installer ISO of a VM that has `flake` set. The lines
# setting `flake` and `host` are put above this by the hypervisor.
set -euo pipefail
export NIX_CONFIG="experimental-features = nix-command flakes"

# Only ever touch a completely blank disk.
mapfile -t disks < <(lsblk -dnpo NAME,TYPE,RM | awk '$2 == "disk" && $3 == 0 && $1 !~ /zram/ { print $1 }')
[ "${#disks[@]}" = 1 ] || { echo "vm-install: expected one disk, found: ${disks[*]}"; exit 1; }
disk=${disks[0]}
if [ -n "$(wipefs -n "$disk")" ]; then
  echo "vm-install: $disk is not blank, leaving it alone (wipefs -a $disk to reinstall)"
  exit 1
fi

# Wait for the network, and fail before partitioning if the host does not exist.
system="$flake#nixosConfigurations.\"$host\".config"
for try in $(seq 30); do
  disko=$(nix eval --no-write-lock-file "$system" --apply 'c: (c.disko.devices.disk or { }) != { }') && break
  [ "$try" != 30 ] || exit 1
  sleep 10
done

if [ "$disko" = true ]; then
  # The flake describes its own disks.
  script=$(nix build --no-write-lock-file --no-link --print-out-paths "$system.system.build.diskoScript")
  "$script"
else
  # A 1 GiB ESP labelled ESP and an ext4 root labelled nixos.
  printf 'label: gpt\nsize=1GiB, type=U\ntype=L\n' | sfdisk "$disk"
  udevadm settle
  part() { lsblk -lnpo NAME,TYPE "$disk" | awk '$2 == "part" { print $1 }' | sed -n "$1p"; }
  mkfs.fat -F 32 -n ESP "$(part 1)"
  mkfs.ext4 -q -L nixos "$(part 2)"
  udevadm settle
  mount -t ext4 "$(part 2)" /mnt
  mkdir -p /mnt/boot
  mount -t vfat -o umask=0077 "$(part 1)" /mnt/boot
fi

nixos-install --no-write-lock-file --no-root-passwd --flake "$flake#$host"
echo "vm-install: done, rebooting"
systemctl reboot
