# C / C++ with clangd, clang-format, codelldb and cmake-tools.
{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.myConfig.apps.editors.neovim.languages.c;
in
{
  options.myConfig.apps.editors.neovim.languages.c.enable =
    lib.mkEnableOption "C/C++ support in Neovim";

  config = lib.mkIf (config.myConfig.apps.editors.neovim.enable && cfg.enable) {
    programs.nvf.settings.vim = {
      languages = {
        clang = {
          enable = true;
          lsp.servers = [ "clangd" ];
          format.type = [ "clang-format" ];
          dap.enable = true;
        };
        cmake.enable = true;
      };

      lsp.servers.clangd.cmd = lib.mkForce [
        "${pkgs.clang-tools}/bin/clangd"
        "--background-index"
        "--clang-tidy"
        "--header-insertion=iwyu"
        "--completion-style=detailed"
        "--function-arg-placeholders"
        # nvim and the other clients here speak utf-16
        "--offset-encoding=utf-16"
      ];

      extraPackages = [
        pkgs.cmake
        pkgs.gnumake
      ];

      extraPlugins.cmake-tools = {
        package = pkgs.vimPlugins.cmake-tools-nvim;
        setup = ''
          require("cmake-tools").setup({
            cmake_build_directory = "build",
            -- clangd only finds real include paths through compile_commands.json
            cmake_soft_link_compile_commands = true,
            cmake_dap_configuration = {
              name = "cpp",
              type = "codelldb",
              request = "launch",
              stopOnEntry = false,
              runInTerminal = true,
            },
          })
        '';
      };
    };
  };
}
