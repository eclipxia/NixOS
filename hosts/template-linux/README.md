# template-linux

Starting point for a new x86_64 Linux machine. Every option is present and
switched off, so it evaluates as-is and stays correct as the modules change.

## New machine

1. `cp -r hosts/template-linux hosts/<name>`
2. On the machine: `nixos-generate-config --show-hardware-config > hosts/<name>/hardware-configuration.nix`
3. Add to `flake.nix`:
   ```nix
   <name> = mkHost {
     hostname = "<name>";
     system = "x86_64-linux";
     username = "eclipxia";
   };
   ```
4. Edit the files, turning on what the machine needs:

| File | What it sets |
|---|---|
| `system.nix` | boot loader, time zone, `stateVersion` |
| `kernel.nix` | kernel choice, parameters, sysctl, firmware |
| `graphics.nix` | amd / intel / nvidia drivers |
| `gaming.nix` | Steam, Proton, gamemode, gamescope, launchers, controllers, Sunshine |
| `social.nix` | Signal, Telegram, Vesktop, Equibop |
| `shell.nix` | login shell, bash, zsh (ships `modules/shell/zshrc.nix`) |
| `dev.nix` | Java JDKs (Gradle, Maven) and .NET SDKs for C# |
| `desktop.nix` | window managers, audio, bluetooth, bar, printing, file managers |
| `apps.nix` | Neovim (per language), browsers, user packages |
| `services.nix` | Tailscale, SSH server, Docker, KDE Connect, OpenRGB, your own systemd services |
| `security.nix` | firewall, AppArmor, logs, network monitoring, agenix secrets |
| `cloud.nix` | cloud drives through rclone |
| `virtualisation.nix` | virtual machines ([virt-nix](https://github.com/eclipxia/virt-nix)) |

5. `git add hosts/<name>` (flakes ignore untracked files), then
   `nixos-rebuild build --flake .#<name>` and, when happy,
   `sudo nixos-rebuild switch --flake .#<name>`.

Use a hostname with letters, digits and dashes only (no underscores).
