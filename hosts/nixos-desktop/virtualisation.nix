# Virtual machines. See https://github.com/eclipxia/virt-nix for every option.
{ inputs, ... }:
{
  virt-nix = {
    enable = false; # no libvirt, QEMU or virt-manager; VMs below are not created
    inherit (inputs.self) nixosConfigurations; # what `nixos = "name"` can name
    vms = {
      # NixOS, configured in hosts/nixos-vm; its hardware is in vm.nix there.
      nixos-vm = import ../nixos-vm/vm.nix;
      # NixOS installed from a flake by the ISO, on the first start.
      # from-iso = {
      #   iso = "/home/eclipxia/Downloads/nixos-minimal.iso";
      #   flake = "github:eclipxia/NixOS#nixos-vm";
      # };

      # windows = {
      #   iso = "/home/eclipxia/Downloads/Win11.iso";
      #   os = "win11";
      #   secureBoot = true;
      #   memory = 8192; # MiB
      #   cpus = 8;
      #   disk = 128; # GiB
      #   diskPath = "/mnt/data/vms/windows.qcow2";
      #   interfaces = [
      #     { type = "nat"; ip = "192.168.122.20/24"; }
      #     { type = "segment"; name = "lab"; } # set its address inside Windows
      #   ];
      # };
    };
  };
}
