# Login shell and shell config.
{
  myConfig.shell = {
    defaultShell = "zsh"; # bash | zsh, null = platform default
    bash.enable = false;
    aliases = [
      # "gs=git status" # name=command, for bash and zsh
    ];
    init = [
      # "export EDITOR=nvim" # shell code for interactive bash and zsh
    ];
    tmux = {
      enable = false; # ships modules/shell/tmux.conf as /etc/tmux.conf (Ctrl-a prefix)
      workmux.enable = false; # worktree windows + agent dashboard (flake input)
    };
    zsh = {
      enable = false; # modules/shell/zshrc.nix as /etc/zshrc
      # starship.config = null; # skip the shipped modules/shell/starship.toml
      tools.enable = false; # fzf, starship, zoxide, eza, zsh plugins
    };
  };

  # fzg, fzp, fzsp project pickers and tmux-dev (flake input)
  programs.fzg = {
    enable = false;
    # searchPaths = [ "~/git" "~/Documents" ]; # where fzg looks for repos
    # projectsDir = "~/git"; # fzp
    # schoolDir = "~/Documents/school"; # fzsp
  };
}
