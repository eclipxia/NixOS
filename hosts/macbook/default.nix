# The MacBook (nix-darwin). Laid out like hosts/nixos-desktop.
{ username, ... }:
{
  imports = [
    ./apps.nix
    ./shell.nix
    ./dev.nix
  ];

  # Lets the NixOS desktop run `rebuild-mac` over Tailscale: its public key may
  # log in here (Remote Login must be on in System Settings > General > Sharing).
  users.users.${username}.openssh.authorizedKeys.keys = [
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIJd5g9ugaSbL8KAzJb4BX5aeM8CBhw6W3JCSg6Fu169k nixos-desktop"
  ];
}
