# Virtual machines (virt-nix) and containers.
# Every VM option: https://github.com/eclipxia/virt-nix
{
  config,
  inputs,
  lib,
  username,
  ...
}:
{
  virt-nix = {
    enable = false; # libvirt, QEMU and virt-manager
    inherit (inputs.self) nixosConfigurations; # what `nixos = "name"` can name
    # A rebuild creates the missing VMs, powered off; start them in virt-manager.
    vms = {
      # windows = {
      #   iso = "/home/me/Downloads/Win11.iso";
      #   os = "win11";
      #   secureBoot = true;
      #   memory = 8192; # MiB
      #   cpus = 8;
      #   disk = 128; # GiB
      #   diskPath = "/var/lib/libvirt/images/windows.qcow2";
      #   virtio = true; # faster, but Windows setup needs the driver disc
      #   extraDisks = [ { size = 500; } ];
      #   shares.music = "/home/me/Music"; # virtiofs, by tag
      #   hostDevices = [ "0000:01:00.0" ]; # PCI address or USB vendor:product
      #   interfaces = [
      #     { type = "nat"; ip = "192.168.122.20/24"; }
      #     { type = "bridge"; name = "br0"; } # the host needs br0 first
      #     { type = "segment"; name = "lab"; } # private LAN between VMs
      #   ];
      #   autostart = false;
      #   applyChanges = true; # false keeps edits made in virt-manager
      #   extraArgs = [ ]; # further virt-install arguments
      # };

      # A NixOS host of this flake, copied onto the disk; see hosts/nixos-vm.
      # nixos-vm = import ../nixos-vm/vm.nix;

      # A flake host installed by the NixOS ISO on the first start.
      # server = {
      #   iso = "/home/me/Downloads/nixos-minimal.iso";
      #   flake = "github:owner/repo#server";
      #   memory = 8192;
      # };
    };
  };

  # Lets your user manage the VMs without a password.
  users.users.${username}.extraGroups = lib.optional config.virt-nix.enable "libvirtd";

  virtualisation.docker.enable = false;
}
