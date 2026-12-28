# Virtual machines. See https://github.com/eclipxia/virt-nix for every option.
{ inputs, ... }:
{
  virt-nix = {
    # Off: add `enable = true;` for libvirt, QEMU, virt-manager and the VMs below.
    inherit (inputs.self) nixosConfigurations; # what `nixos = "name"` can name
    vms = {
      # NixOS, configured in hosts/nixos-vm; its hardware is in vm.nix there.
      nixos-vm = import ../nixos-vm/vm.nix;
    };
  };
}
