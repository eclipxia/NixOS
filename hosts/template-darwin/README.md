# template-darwin

Starting point for a new Mac (nix-darwin). Every option is present and switched
off, so it evaluates as-is and stays correct as the modules change. It only
lists options that work on macOS; the Linux-only ones (GIMP, OBS, browsers,
desktops, gaming, kernel, security) are left out.

## New machine

1. `cp -r hosts/template-darwin hosts/<name>`
2. Add to `flake.nix`:
   ```nix
   <name> = mkHost {
     hostname = "<name>";
     system = "aarch64-darwin"; # "x86_64-darwin" for an Intel Mac
     username = "<macOS short username>";
   };
   ```
3. Edit the files, turning on what the machine needs:

| File | What it sets |
|---|---|
| `shell.nix` | login shell, zsh (ships `modules/shell/zshrc.nix`), tmux |
| `dev.nix` | Java JDKs (Gradle, Maven) and .NET SDKs for C# |
| `apps.nix` | Neovim (per language), JetBrains, LLM CLIs, office apps, user packages |
| `services.nix` | Tailscale, SSH server |

4. `git add hosts/<name>` (flakes ignore untracked files), then
   `darwin-rebuild build --flake .#<name>` and, when happy,
   `sudo darwin-rebuild switch --flake .#<name>`.

Use a hostname with letters, digits and dashes only (no underscores).
