# The virtual hardware of this machine, read by the hypervisor
# (hosts/nixos-desktop/virtualisation.nix) and by the guest (default.nix).
{
  nixos = "nixos-vm";
  memory = 4096; # MiB
  cpus = 4;
  disk = 64; # GiB
  # diskPath = "/var/lib/libvirt/images/nixos-vm.qcow2";

  interfaces = [
    # NAT with a fixed address. Drop `ip` for DHCP.
    {
      type = "nat";
      ip = "192.168.122.10/24";
    }
    # A second card on your real LAN (the host needs a br0 bridge first).
    # { type = "bridge"; name = "br0"; ip = "192.168.1.50/24"; gateway = "192.168.1.1"; dns = [ "192.168.1.1" ]; }
    # A private network between VMs.
    # { type = "segment"; name = "lab"; ip = "10.10.0.10/24"; }
  ];
}
