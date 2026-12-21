{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.myConfig.apps.neovim.languages.python;
  inherit (lib.generators) mkLuaInline;
in
{
  options.myConfig.apps.neovim.languages.python.enable =
    lib.mkEnableOption "Python support in Neovim";

  config = lib.mkIf (config.myConfig.apps.neovim.enable && cfg.enable) {
    programs.nvf.settings.vim = {
      languages.python = {
        enable = true;
        # pylsp = jedi + rope; ruff for diagnostics/fixes. No type checker.
        lsp.servers = [
          "python-lsp-server"
          "ruff"
        ];
        format.type = [
          "isort"
          "black"
        ];
        dap.enable = true;
      };

      extraPackages = [
        pkgs.pylint
        pkgs.python3Packages.pylsp-rope
      ];

      formatter.conform-nvim.setupOpts.formatters.black.prepend_args = [
        "--line-length"
        "80"
      ];

      lsp.servers.python-lsp-server.settings.pylsp.plugins = {
        jedi = { };
        rope_autoimport = {
          enabled = true;
          completions.enabled = true;
        };
        rope_completion.enabled = false;
        pycodestyle.enabled = false;
        pyflakes.enabled = false;
        mccabe.enabled = false;
        autopep8.enabled = false;
        yapf.enabled = false;
        pylint.enabled = false;
      };
      # Hover is pylsp's job.
      lsp.servers.ruff.on_attach = mkLuaInline ''
        function(client) client.server_capabilities.hoverProvider = false end
      '';

      diagnostics.nvim-lint.linters_by_ft.python = [ "pylint" ];
      luaConfigRC.python = inputs.nvf.lib.nvim.dag.entryAnywhere ''
        vim.schedule(function() require("python_lint").setup() end)
      '';
    };
  };
}
