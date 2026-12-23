# Login shell and shell config.
{
  myConfig.shell = {
    defaultShell = "zsh"; # bash | zsh, null = platform default
    bash.enable = false;
    aliases = [
      # name=command, for bash and zsh
      "nano=nvim"
      "cp=cp -r"
      "g=git"
      "v=nvim"
      "tree=eza --color always --icons --hyperlink --group-directories-first --tree"
      "l=eza --color always --icons --hyperlink"
      "l1=eza --color always --icons --hyperlink --group-directories-first --tree --level=1"
      "l2=eza --color always --icons --hyperlink --group-directories-first --tree --level=2"
      "l3=eza --color always --icons --hyperlink --group-directories-first --tree --level=3"
      "ll=eza --color always --icons --hyperlink --group-directories-first --tree --level=1 --long --header --inode --links"
      "la=eza --color always --icons --hyperlink --group-directories-first --tree --level=1 --long --header --inode --links --all"
    ];
    init = [
      # "export EDITOR=nvim" # shell code for interactive bash and zsh
    ];
    tmux = {
      enable = true; # ships modules/shell/tmux.conf as /etc/tmux.conf (Ctrl-a prefix)
      workmux.enable = true; # worktree windows + agent dashboard (flake input)
    };
    zsh = {
      enable = true; # ships modules/shell/zshrc as /etc/zshrc
      # zshrc = ../../modules/shell/zshrc; # file installed as /etc/zshrc
      # starship.config = null; # skip the shipped modules/shell/starship.toml
      fzg = {
        enable = true; # fzg, fzp, fzsp project pickers
        # searchPaths = [ "~/git" "~/Documents" ]; # where fzg looks for repos
        # projectsDir = "~/git"; # fzp
        # schoolDir = "~/Documents/school"; # fzsp
      };
      tools.enable = true; # fzf, starship, zoxide, eza, zsh plugins
    };
  };
}
