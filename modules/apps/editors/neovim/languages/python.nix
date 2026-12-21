{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.myConfig.apps.editors.neovim.languages.python;
  inherit (lib.generators) mkLuaInline;
  # Route pylint through the active venv.
  pylintVenv = ''
    local lint = require("lint")
    local function venv_python()
        local bin = vim.fn.has("win32") == 1 and "Scripts/python.exe" or "bin/python"
        if vim.env.VIRTUAL_ENV then
            local candidate = vim.env.VIRTUAL_ENV .. "/" .. bin
            if vim.fn.executable(candidate) == 1 then
                return candidate
            end
        end
        local venv_dir = vim.fs.find({ ".venv", "venv", ".env", "env" }, {
            upward = true,
            path = vim.fn.expand("%:p:h"),
            type = "directory",
        })[1]
        if venv_dir then
            local candidate = venv_dir .. "/" .. bin
            if vim.fn.executable(candidate) == 1 then
                return candidate
            end
        end
        return "python3"
    end
    lint.linters.pylint.cmd = venv_python
    lint.linters.pylint.args = {
        "-m",
        "pylint",
        "-f",
        "json",
        "--from-stdin",
        function()
            return vim.api.nvim_buf_get_name(0)
        end,
    }
  '';
in
{
  options.myConfig.apps.editors.neovim.languages.python.enable =
    lib.mkEnableOption "Python support in Neovim";

  config = lib.mkIf (config.myConfig.apps.editors.neovim.enable && cfg.enable) {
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
        vim.schedule(function()
        ${pylintVenv}
        end)
      '';
    };
  };
}
