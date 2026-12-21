# Virtual hardware, networking, users and SSH for the Hetzner Cloud VPS.
{ lib, modulesPath, username, ... }:
let
  # Public half of ~/.ssh/id_hetzner_fedora. Never put the private key here.
  sshKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIFwyZ0Ak4A+nXtedQEIfL+I+oQo69/JtIRiPqx2e/m2E hetzner";
in
{
  imports = [ (modulesPath + "/profiles/qemu-guest.nix") ];

  boot.initrd.availableKernelModules = [
    "ata_piix"
    "uhci_hcd"
    "virtio_pci"
    "virtio_scsi"
    "sd_mod"
    "sr_mod"
  ];

  nixpkgs.hostPlatform = "x86_64-linux";

  # modules/nixos enables NetworkManager for desktops; a server wants plain DHCP.
  networking.networkmanager.enable = lib.mkForce false;
  networking.useDHCP = lib.mkForce true;

  time.timeZone = lib.mkForce "UTC";

  # Key-only login. There is no password for either account.
  users.users.${username}.openssh.authorizedKeys.keys = [ sshKey ];
  users.users.root.openssh.authorizedKeys.keys = [ sshKey ];
  security.sudo.wheelNeedsPassword = false;

  # Lets wheel users receive unsigned store paths, so nixos-rebuild --target-host
  # works as eclipxia and not only as root.
  nix.settings.trusted-users = [ "@wheel" ];

  services.openssh = {
    enable = true;
    settings = {
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
      PermitRootLogin = "prohibit-password";
    };
  };

  networking.firewall = {
    enable = true;
    allowedTCPPorts = [
      22
      80
      443
    ];
  };

  # Set once to the release you install, never bump it afterwards.
  system.stateVersion = "26.11";
}
