# The MacBook (nix-darwin). Laid out like hosts/nixos-desktop.
{ inputs, username, ... }:
{
  imports = [
    inputs.kiwidesk-config.darwinModules.default
    ./apps.nix
    ./shell.nix
    ./dev.nix
    ./homebrew.nix
  ];

  # Remote Login (sshd), so the desktop can run `rebuild-mac` over Tailscale.
  services.openssh.enable = true;

  # Keep running with the lid closed, so ssh keeps working. A closed MacBook in
  # a bag stays awake and warm; `sudo pmset -a disablesleep 0` undoes it.
  system.activationScripts.postActivation.text = ''
    /usr/bin/pmset -a disablesleep 1
  '';

  # Its public key may log in here.
  users.users.${username}.openssh.authorizedKeys.keys = [
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIJd5g9ugaSbL8KAzJb4BX5aeM8CBhw6W3JCSg6Fu169k nixos-desktop"
  ];
}
