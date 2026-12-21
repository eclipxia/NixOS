# Shells, shared by NixOS and nix-darwin. Everything is off until a host
# enables it, e.g. myConfig.shell.zsh.enable = true;
{
  config,
  lib,
  pkgs,
  username,
  ...
}:
let
  cfg = config.myConfig.shell;
  fzg = cfg.zsh.fzg;

  # "~/x" -> "$HOME/x"; the login environment expands $HOME when it is read.
  expandHome =
    path:
    if lib.hasPrefix "~/" path then
      "$HOME/${lib.removePrefix "~/" path}"
    else if path == "~" then
      "$HOME"
    else
      path;

  # tmux-dev: nvim + claude + a spare shell in one tmux session per project.
  tmuxDev = pkgs.writeShellScriptBin "tmux-dev" ''
    export PATH=${
      lib.makeBinPath (
        with pkgs;
        [
          tmux
          fzf
          git
          findutils
          gnugrep
          gnused
          gawk
          coreutils
        ]
      )
    }:$PATH
    ${lib.removePrefix "#!/usr/bin/env bash\n" (builtins.readFile ./tmux-dev)}
  '';
in
{
  options.myConfig.shell = {
    defaultShell = lib.mkOption {
      type = lib.types.nullOr (
        lib.types.enum [
          "bash"
          "zsh"
        ]
      );
      default = null;
      description = "Login shell of the main user. null leaves the platform default.";
    };

    bash.enable = lib.mkEnableOption "bash (with programmable completion)";

    zsh = {
      enable = lib.mkEnableOption "zsh, shipping the zshrc kept in this repo";

      zshrc = lib.mkOption {
        type = lib.types.path;
        default = ./zshrc;
        description = ''
          File installed as the system-wide interactive zsh config (/etc/zshrc,
          so it applies to every user and a ~/.zshrc still runs after it).
          The default is modules/shell/zshrc.
        '';
      };

      fzg = {
        enable = lib.mkEnableOption ''
          the project pickers from modules/shell/project-fzf.sh: `fzg` (pick a
          git repo, then a branch, and open its worktree in tmux), `fzp` (pick a
          project directory) and `fzsp` (pick a school project). Always installs
          `tmux-dev` (nvim, claude and a spare shell in one tmux session) and tmux
        '';

        searchPaths = lib.mkOption {
          type = lib.types.listOf lib.types.str;
          default = [
            "~/git"
            "~/Documents"
          ];
          example = [
            "~/git"
            "~/work"
          ];
          description = "Directories `fzg` searches (recursively) for git repositories. `~/` is the home directory.";
        };

        projectsDir = lib.mkOption {
          type = lib.types.str;
          default = "~/git";
          description = "Directory whose subdirectories `fzp` lists.";
        };

        schoolDir = lib.mkOption {
          type = lib.types.str;
          default = "~/Documents/school";
          description = "Directory whose subdirectories `fzsp` lists.";
        };
      };

      starship.config = lib.mkOption {
        type = lib.types.nullOr lib.types.path;
        default = ./starship.toml;
        description = ''
          Starship prompt config, installed as /etc/starship.toml and selected
          with STARSHIP_CONFIG by the zshrc (so it wins over
          ~/.config/starship.toml). The default is modules/shell/starship.toml;
          null leaves starship on its own lookup.
        '';
      };

      tools.enable = lib.mkEnableOption ''
        the programs and plugins the shipped zshrc uses: fzf, starship,
        zoxide, eza, zsh-autosuggestions, fzf-tab and fast-syntax-highlighting
      '';
    };
  };

  config = lib.mkMerge [
    (lib.mkIf cfg.bash.enable {
      programs.bash.completion.enable = true;
    })

    (lib.mkIf cfg.zsh.enable {
      programs.zsh = {
        enable = true;
        # The zshrc runs its own compinit (with its own dump file), so the
        # system one would only run it twice.
        enableCompletion = false;
        interactiveShellInit = ''
          # completions of everything installed system-wide
          fpath=(/run/current-system/sw/share/zsh/site-functions $fpath)
          ${lib.optionalString cfg.zsh.tools.enable ''
            # where the zshrc finds its plugins
            NIX_FZF_TAB=${pkgs.zsh-fzf-tab}/share/fzf-tab
            NIX_FAST_SYNTAX_HIGHLIGHTING=${pkgs.zsh-fast-syntax-highlighting}/share/zsh/plugins/fast-syntax-highlighting
            NIX_ZSH_AUTOSUGGESTIONS=${pkgs.zsh-autosuggestions}/share/zsh/plugins/zsh-autosuggestions
          ''}
          ${lib.optionalString (cfg.zsh.starship.config != null) ''
            export STARSHIP_CONFIG=/etc/starship.toml
          ''}
          ${builtins.readFile cfg.zsh.zshrc}
        '';
      };
    })

    (lib.mkIf (cfg.zsh.enable && cfg.zsh.starship.config != null) {
      environment.etc."starship.toml".source = cfg.zsh.starship.config;
    })

    (lib.mkIf fzg.enable {
      assertions = [
        {
          assertion = cfg.zsh.enable;
          message = "myConfig.shell.zsh.fzg needs myConfig.shell.zsh.enable (the pickers are zsh functions).";
        }
      ];

      # tmux-dev always comes with fzg: fzg opens each worktree through it.
      environment = {
        systemPackages = [
          pkgs.fzf
          pkgs.tmux
          tmuxDev
        ];
        # Read by project-fzf.sh and tmux-dev, in zsh and in their own processes.
        variables = {
          FZG_PATHS = lib.concatMapStringsSep ":" expandHome fzg.searchPaths;
          FZP_ROOT = expandHome fzg.projectsDir;
          FZSP_ROOT = expandHome fzg.schoolDir;
          NIX_PROJECT_FZF = "${./project-fzf.sh}";
        };
      };
    })

    (lib.mkIf (cfg.zsh.enable && cfg.zsh.tools.enable) {
      environment.systemPackages = with pkgs; [
        fzf
        starship
        zoxide
        eza
        zsh-autosuggestions
        zsh-fzf-tab
        zsh-fast-syntax-highlighting
      ];
    })

    (lib.mkIf (cfg.defaultShell != null) {
      users.users.${username}.shell = lib.mkForce pkgs.${cfg.defaultShell};
    })
  ];
}
