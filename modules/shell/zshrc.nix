# The default zshrc, installed as /etc/zshrc by ./default.nix.
{
  lib,
  pkgs,
  # myConfig.shell.zsh.tools.enable and .fzg.enable
  tools,
  fzg,
  # built in ./default.nix, which patches it for macOS
  fzfTab,
}:
let
  inherit (pkgs.stdenv.hostPlatform) isDarwin;
in
lib.concatStrings [
  ''
    stty -ixon
    unset SSH_AGENT_PID
    unset SSH_AUTH_SOCK
    bindkey -v

    # completion system (must come before fzf-tab)
  ''
  (lib.optionalString isDarwin ''
    FPATH=/usr/share/zsh/site-functions:$FPATH
    [[ -n "$(command -v brew)" ]] && FPATH=$(brew --prefix)/share/zsh-completions:$FPATH
  '')
  ''
    autoload -Uz compinit
    mkdir -p ~/.zsh/cache
    compinit -d ~/.zsh/cache/zcompdump
    zmodload zsh/complist
    zstyle ':completion:*' menu no
    zstyle ':completion:*' group-name '''
    zstyle ':completion:*:descriptions' format '[%d]'
    zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'
    # drop the green/blue backgrounds LS_COLORS gives world-writable (ow/tw) and sticky (st) dirs
    _lsc=(''${(s.:.)LS_COLORS})
    _lsc=(''${_lsc:#(tw|ow|st)=*} 'tw=01;34' 'ow=01;34' 'st=01;34')
    zstyle ':completion:*' list-colors $_lsc
    export LS_COLORS=''${(j.:.)_lsc}
    unset _lsc
    zstyle ':fzf-tab:*' switch-group '<' '>'
    zstyle ':fzf-tab:complete:cd:*' fzf-preview 'eza -1 --color=always --icons=always $realpath 2>/dev/null'

    # fzf colors (explicit hex: kitty's color8 is black on a black bg, so defaults vanish)
    export FZF_DEFAULT_OPTS="$FZF_DEFAULT_OPTS \
    --color=fg:#abb2bf,bg:#000000,hl:#4aa5f0 \
    --color=fg+:#e6e6e6,bg+:#2c313a,hl+:#61afef \
    --color=info:#d18f52,prompt:#c162de,pointer:#e05561 \
    --color=marker:#8cc265,spinner:#42b3c2,header:#5c6370 \
    --color=border:#3e4451,gutter:#000000,label:#abb2bf,query:#e6e6e6"

  ''
  (lib.optionalString tools ''
    # fzf keybindings first, then fzf-tab, then plugins that wrap widgets
    source <(${lib.getExe pkgs.fzf} --zsh)
    source ${fzfTab}/share/fzf-tab/fzf-tab.plugin.zsh
    source ${pkgs.zsh-autosuggestions}/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh
    source ${pkgs.zsh-fast-syntax-highlighting}/share/zsh/plugins/fast-syntax-highlighting/fast-syntax-highlighting.plugin.zsh
    eval "$(${lib.getExe pkgs.starship} init zsh)"
    eval "$(${lib.getExe pkgs.zoxide} init zsh)"
    # nix-shell, nix develop and nix shell start zsh instead of bash
    eval "$(${lib.getExe pkgs.nix-your-shell} zsh)"
  '')
  (lib.optionalString fzg "source ${./project-fzf.sh}\n")
  ''
    export MANPAGER='nvim +Man!'
  ''
  (
    if isDarwin then
      ''
        alias rebuild='sudo -H darwin-rebuild switch --flake ~/git/NixOS#$(hostname -s)'
        alias update='nix flake update --flake ~/git/NixOS && sudo -H darwin-rebuild switch --flake ~/git/NixOS#$(hostname -s)'
      ''
    else
      ''
        # Rebuild the MacBook from here over Tailscale. The Mac builds itself (a
        # Linux box cannot build aarch64-darwin), so it pulls from GitHub: push first.
        rebuild-mac() {
          local repo=~/git/NixOS
          git -C $repo fetch -q || return
          if [[ -n $(git -C $repo log '@{u}..HEAD' --oneline) ]]; then
            echo "rebuild-mac: unpushed commits, push first (the Mac pulls from GitHub)" >&2
            return 1
          fi
          ssh -t ''${1:-macbook} "zsh -lc 'cd ~/git/NixOS && git pull --rebase --autostash && sudo -H darwin-rebuild switch --flake .#macbook'"
        }
        alias rebuild='sudo nixos-rebuild switch --flake ~/git/NixOS#$(hostname)'
        alias update='nix flake update --flake ~/git/NixOS && sudo nixos-rebuild switch --flake ~/git/NixOS#$(hostname)'
      ''
  )
  ''
    alias nano="nvim"
    alias cp="cp -r"
    alias g="git"
    alias v="nvim"
    alias tree='eza --color always --icons --hyperlink --group-directories-first --tree'
    alias l='eza --color always --icons --hyperlink'
    alias l1='eza --color always --icons --hyperlink --group-directories-first --tree --level=1'
    alias l2='eza --color always --icons --hyperlink --group-directories-first --tree --level=2'
    alias l3='eza --color always --icons --hyperlink --group-directories-first --tree --level=3'
    alias ll='eza --color always --icons --hyperlink --group-directories-first --tree --level=1 --long --header --inode --links'
    alias la='eza --color always --icons --hyperlink --group-directories-first --tree --level=1 --long --header --inode --links --all'
    alias brew-updrade="brew upgrade; brew cleanup"
    alias javaInstalled='ls ~/.sdkman/candidates/java | grep -v "^current$"'
  ''
  (lib.optionalString isDarwin ''
    export PATH="/opt/homebrew/opt/tcl-tk/bin:$PATH"
    export LDFLAGS="-L/opt/homebrew/opt/tcl-tk/lib"
    export CPPFLAGS="-I/opt/homebrew/opt/tcl-tk/include"
    export PKG_CONFIG_PATH="/opt/homebrew/opt/tcl-tk/lib/pkgconfig"
    export PATH="/opt/homebrew/opt/util-linux/bin:$PATH"
    export PATH="/opt/homebrew/opt/util-linux/sbin:$PATH"
  '')
  ''
    export FUNCNEST=100
    extract() {
      for archive in "$@"; do
        if [ -f "$archive" ]; then
          case $archive in
          *.tar.gz) tar xvzf "$archive" ;;
          *.tar.bz2) tar xvjf "$archive" ;;
          *.bz2) bunzip2 "$archive" ;;
          *.tar.xz) tar xf "$archive" ;; 
          *.rar) rar x "$archive" ;;
          *.gz) gunzip "$archive" ;;
          *.tar) tar xvf "$archive" ;;
          *.tbz2) tar xvjf "$archive" ;;
          *.tgz) tar xvzf "$archive" ;;
          *.zip) unzip "$archive" ;;
          *.Z) uncompress "$archive" ;;
          *.7z) 7z x "$archive" ;;
          *) echo "don't know how to extract '$archive'..." ;;
          esac
        else
          echo "'$archive' is not a valid file!"
        fi
      done
    }

    # Created by `pipx` on 2025-09-05 16:22:07
    export PATH="$PATH:$HOME/.local/bin"
    alias cs="cd $HOME/Documents/school"

    export PATH="$HOME/.jenv/bin:$PATH"
    command -v jenv &>/dev/null && eval "$(jenv init -)"

    #THIS MUST BE AT THE END OF THE FILE FOR SDKMAN TO WORK!!!
    export SDKMAN_DIR="$HOME/.sdkman"
    [[ -s "$HOME/.sdkman/bin/sdkman-init.sh" ]] && source "$HOME/.sdkman/bin/sdkman-init.sh"
    export PATH="$HOME/bin:$PATH"
    export PATH="$PATH:$HOME/.dotnet/tools"

    # sqlcmd workaround for azure-sql-edge self-signed cert (negative serial)
    export GODEBUG=x509negativeserial=1

    export PATH="$PATH:/opt/mssql-tools18/bin"

    alias live-server="npx live-server"
  ''
]
