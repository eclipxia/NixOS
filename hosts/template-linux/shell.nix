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
      enable = false; # ships modules/shell/zshrc as /etc/zshrc
      # zshrc = ../../modules/shell/zshrc; # file installed as /etc/zshrc
      # starship.config = null; # skip the shipped modules/shell/starship.toml
      fzg = {
        enable = false; # fzg, fzp, fzsp project pickers
        # searchPaths = [ "~/git" "~/Documents" ]; # where fzg looks for repos
        # projectsDir = "~/git"; # fzp
        # schoolDir = "~/Documents/school"; # fzsp
      };
      tools.enable = false; # fzf, starship, zoxide, eza, zsh plugins
    };
  };
}
