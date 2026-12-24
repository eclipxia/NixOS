# A NixOS virtual machine. hosts/nixos-desktop/virtualisation.nix creates it;
# afterwards it is updated from inside like any other host:
#   sudo nixos-rebuild switch --flake github:eclipxia/NixOS#nixos-vm
# Laid out like any host, so the myConfig.* options work here too.
{
  inputs,
  modulesPath,
  username,
  ...
}:
{
  imports = [
    # The disk layout and boot loader of the image the VM starts from.
    "${modulesPath}/virtualisation/disk-image.nix"
    "${modulesPath}/profiles/qemu-guest.nix"
    inputs.virt-nix.nixosModules.guest
  ];

  virt-nix.guest = { inherit (import ./vm.nix) interfaces; };

  nixpkgs.hostPlatform = "x86_64-linux";

  # For the first console login only: run `passwd` afterwards. This repo is
  # public, so treat it as known; SSH takes keys only.
  users.users.${username} = {
    initialPassword = "nixos";
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIJd5g9ugaSbL8KAzJb4BX5aeM8CBhw6W3JCSg6Fu169k nixos-desktop"
    ];
  };

  services.openssh = {
    enable = true;
    settings.PasswordAuthentication = false;
  };
  services.qemuGuest.enable = true;
  services.spice-vdagentd.enable = true; # clipboard and screen resizing

  # The release it was first installed with; never bump it.
  system.stateVersion = "26.11";
}
