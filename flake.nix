{
  description = "Personal NixOS + nix-darwin configuration";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    # Fallback for packages broken on unstable; available as `pkgs-stable`.
    nixpkgs-stable.url = "github:NixOS/nixpkgs/nixos-26.11";

    nvf = {
      url = "github:NotAShelf/nvf";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Plugins that nixpkgs does not package; pinned in flake.lock.
    plugin-html-css = {
      url = "github:Jezda1337/nvim-html-css";
      flake = false;
    };
    plugin-mdkite = {
      url = "github:selimacerbas/mdkite.nvim";
      flake = false;
    };
    plugin-kitehost = {
      url = "github:selimacerbas/kitehost.nvim";
      flake = false;
    };
    plugin-sqlserver = {
      url = "github:NicholasMata/sqlserver.nvim";
      flake = false;
    };
    plugin-table-nvim = {
      url = "github:SCJangra/table-nvim";
      flake = false;
    };

    # Private repo, so fetched over SSH.
    displayctl = {
      url = "git+ssh://git@github.com/hermetic-foundation/displayctl.git";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Provides the qs-bar package and module.
    quickshell-config = {
      url = "github:eclipxia/quickshell-config";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # KiwiDesk config and its nix-darwin module (macOS only).
    kiwidesk-config = {
      url = "github:eclipxia/kiwidesk-config";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Declarative libvirt VMs.
    virt-nix = {
      url = "github:eclipxia/virt-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # fzg/fzp/fzsp project pickers and tmux-dev.
    fzg = {
      url = "github:eclipxia/fzg";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Private repo, so fetched over SSH.
    gradleTUI = {
      url = "git+ssh://git@github.com/eclipxia/gradleTUI.git";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Parallel tmux windows with git worktrees; nixpkgs does not package it.
    workmux = {
      url = "github:raine/workmux";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-darwin = {
      url = "github:nix-darwin/nix-darwin";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Installs and pins Homebrew itself so nix-darwin can manage casks.
    nix-homebrew.url = "github:zhaofengli/nix-homebrew";

    # age-encrypted secrets, decrypted at activation; see modules/security/secrets.
    agenix = {
      url = "github:ryantm/agenix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Declarative disk layout. Used by configs that take this flake as an input.
    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    inputs@{ nixpkgs, ... }:
    let
      mkHost = import ./lib/mkHost.nix { inherit inputs; };

      # Systems the dev shell / formatter are provided for.
      systems = [
        "x86_64-linux"
        "aarch64-darwin"
      ];
      forEachSystem = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});
    in
    {
      # sudo nixos-rebuild switch --flake .#nixos-desktop
      nixosConfigurations = {
        # Starting point for new x86_64 machines; see hosts/template-linux/README.md.
        template-linux = mkHost {
          hostname = "template-linux";
          system = "x86_64-linux";
          username = "eclipxia";
        };

        nixos-desktop = mkHost {
          hostname = "nixos-desktop";
          system = "x86_64-linux";
          username = "eclipxia";
        };

        # Virtual machine run by nixos-desktop.
        nixos-vm = mkHost {
          hostname = "nixos-vm";
          system = "x86_64-linux";
          username = "eclipxia";
        };
      };

      # darwin-rebuild switch --flake .#macbook
      darwinConfigurations = {
        # Starting point for new Macs; see hosts/template-darwin/README.md.
        template-darwin = mkHost {
          hostname = "template-darwin";
          system = "aarch64-darwin"; # use "x86_64-darwin" for an Intel Mac
          username = "eclipxia";
        };

        macbook = mkHost {
          hostname = "macbook";
          system = "aarch64-darwin"; # use "x86_64-darwin" for an Intel Mac
          username = "eclipxia";
        };
      };

      formatter = forEachSystem (pkgs: pkgs.nixfmt-tree);

      devShells = forEachSystem (pkgs: {
        default = pkgs.mkShell {
          packages = with pkgs; [
            git
            nil
            nixfmt
            statix
            deadnix
          ];
        };
      });
    };
}
