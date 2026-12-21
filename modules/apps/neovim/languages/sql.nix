# SQL / SQL Server. sqls for generic SQL; the T-SQL formatting helpers
# (sql_layout / sql_values / sql_signatures) live in runtime/lua.
{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.myConfig.apps.neovim.languages.sql;
in
{
  options.myConfig.apps.neovim.languages.sql.enable =
    lib.mkEnableOption "SQL / SQL Server support in Neovim";

  config = lib.mkIf (config.myConfig.apps.neovim.enable && cfg.enable) {
    programs.nvf.settings.vim = {
      languages.sql = {
        enable = true;
        lsp.servers = [ "sqls" ];
        # Vim's regex syntax (after/syntax/sql.vim) knows T-SQL; tree-sitter-sql doesn't.
        treesitter.enable = false;
      };

      extraPackages = [ pkgs.sqlfluff ];

      luaConfigRC.sqls = inputs.nvf.lib.nvim.dag.entryAnywhere "require('sqls_setup').setup()";

      # <C-s> menu: connect, run query, ... (SQL Tools Service for SQL Server)
      extraPlugins.sqlserver-nvim = {
        package = pkgs.vimUtils.buildVimPlugin {
          pname = "sqlserver-nvim";
          version = "git";
          src = inputs.plugin-sqlserver;
          doCheck = false;
        };
        setup = ''
          require("sqlserver").setup({
            keymap_prefix = "<C-s>",
            lsp_settings = {
              intelliSense = {
                enableIntellisense = true,
                enableSuggestions = true,
                lowerCaseSuggestions = false,
                enableErrorChecking = true,
                enableQuickInfo = true,
              },
              query = {
                batchSeparator = "GO",
                displayBitAsNumber = true,
                arithAbort = true,
                concatNullYieldsNull = true,
                ansiDefaults = false,
                quotedIdentifier = true,
                ansiNullDefaultOn = true,
                ansiPadding = true,
                ansiWarnings = true,
                ansiNulls = true,
                transactionIsolationLevel = "READ UNCOMMITTED",
                deadlockPriority = "Normal",
              },
              format = {
                useBracketForIdentifiers = false,
                placeCommasBeforeNextStatement = false,
                placeSelectStatementReferencesOnNewLine = true,
                keywordCasing = "Uppercase",
                datatypeCasing = "Uppercase",
                alignColumnDefinitionsInColumns = true,
              },
              piiLogging = false,
            },
          })
        '';
      };
      extraPlugins.vim-easy-align.package = pkgs.vimPlugins.vim-easy-align;

      keymaps = [
        {
          mode = [
            "n"
            "x"
          ];
          key = "ga";
          action = "<Plug>(EasyAlign)";
          noremap = false;
          desc = "Easy align";
        }
      ];

      formatter.conform-nvim.setupOpts = {
        # align_sql_* / sql_layout come from runtime/lua/formatters.lua
        formatters_by_ft.sql = [
          "sqlfluff"
          "align_sql_columns"
          "align_sql_values"
          "sql_layout"
        ];
        formatters.sqlfluff.exit_codes = [
          0
          1
        ];
      };
    };
  };
}
