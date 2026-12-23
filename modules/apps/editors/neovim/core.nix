# Language-independent editor config, ported from the old lazy.nvim setup.
{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.myConfig.apps.editors.neovim;
  inherit (lib.generators) mkLuaInline;

  inherit (config.myConfig.apps.editors.neovim) languages;
  fromInput =
    pname: src:
    pkgs.vimUtils.buildVimPlugin {
      inherit pname src;
      version = "git";
      doCheck = false;
    };

  map = mode: key: action: desc: {
    inherit
      mode
      key
      action
      desc
      ;
    silent = true;
  };
  luaMap =
    mode: key: action: desc:
    (map mode key action desc) // { lua = true; };
in
{
  config = lib.mkIf cfg.enable {
    programs.nvf.settings.vim = {
      viAlias = true;
      vimAlias = true;

      globals = {
        mapleader = " ";
        maplocalleader = " ";
      };

      options = {
        number = true;
        relativenumber = true;
        virtualedit = "block";
        swapfile = false;
        textwidth = 80;
        colorcolumn = "80";
        showmode = false;
        termguicolors = true;
        guifont = "JetBrainsMono Nerd Font:h14";
      };
      spellcheck = {
        enable = true;
        languages = [
          "en_us"
          "fr"
        ];
        # Only where prose lives (the old FileType autocmd).
        programmingWordlist.enable = false;
      };

      theme = {
        enable = true;
        name = "dracula";
        transparent = true;
      };

      statusline.lualine = {
        enable = true;
        setupOpts.options = {
          component_separators = {
            left = " ";
            right = " ";
          };
          section_separators = {
            left = " ";
            right = " ";
          };
        };
      };

      filetree.nvimTree = {
        enable = true;
        setupOpts = {
          sort_by = "case_sensitive";
          view = {
            width = 50;
            side = "right";
            number = false;
            relativenumber = false;
          };
          renderer.group_empty = true;
          filters.dotfiles = false;
          git.enable = true;
          sync_root_with_cwd = false;
          respect_buf_cwd = false;
          actions.change_dir.enable = false;
          update_focused_file.update_root = false;
        };
      };

      git = {
        enable = true;
        gitsigns = {
          enable = true;
          setupOpts = {
            current_line_blame = true;
            current_line_blame_opts = {
              virt_text = true;
              virt_text_pos = "eol";
              delay = 300;
              ignore_whitespace = false;
            };
            current_line_blame_formatter = "<author>, <author_time:%Y-%m-%d> - <summary>";
          };
        };
        vim-fugitive.enable = true;
      };

      autopairs.nvim-autopairs.enable = true;

      # Without this no language installs its treesitter parser (only bash, c,
      # lua, markdown, vim are bundled), so highlighting and rainbow-delimiters
      # do nothing for nix, python, rust and the rest. sql turns it off itself.
      languages.enableTreesitter = true;

      treesitter = {
        enable = true;
        context.enable = true;
        textobjects.enable = true;
      };

      visuals = {
        rainbow-delimiters.enable = true;
        nvim-web-devicons.enable = true;
      };
      ui = {
        colorizer = {
          enable = true;
          setupOpts.filetypes."*" = { };
        };
        noice = {
          enable = true;
          setupOpts = {
            cmdline = {
              enabled = true;
              view = "cmdline_popup";
            };
            messages.enabled = false;
            notify.enabled = false;
            popupmenu.enabled = false;
            lsp = {
              progress.enabled = false;
              hover.enabled = false;
              signature.enabled = false;
              message.enabled = false;
            };
          };
        };
      };

      utility = {
        surround.enable = true;
        undotree.enable = true;
        snacks-nvim = {
          enable = true;
          setupOpts = {
            notifier.enabled = true;
            input.enabled = true;
            picker.enabled = true;
          };
        };
      };

      navigation.harpoon = {
        enable = true;
        mappings = {
          markFile = "<leader>a";
          listMarks = "<leader>m";
          file1 = "<leader>1";
          file2 = "<leader>2";
          file3 = "<leader>3";
          file4 = "<leader>4";
        };
      };

      notes.todo-comments = {
        enable = true;
        setupOpts = {
          keywords = {
            TODO.color = "purple";
            NOTE.color = "green";
            WARN.color = "orange";
          };
          colors = {
            red = [ "#ff5555" ];
            blue = [ "#8be9fd" ];
            yellow = [ "#f1fa8c" ];
            purple = [ "#bd93f9" ];
            green = [ "#50fa7b" ];
            orange = [ "#ffb86c" ];
          };
        };
      };

      terminal.toggleterm = {
        enable = true;
        mappings.open = "<c-\\>";
        setupOpts = {
          direction = "horizontal";
          size = 8;
        };
      };

      presence.neocord = {
        enable = true;
        setupOpts = {
          logo = "auto";
          main_image = "language";
          client_id = "1157438221865717891";
          show_time = true;
          global_timer = true;
        };
      };

      lsp = {
        enable = true;
        inlayHints.enable = true;
      };

      diagnostics = {
        enable = true;
        config = {
          virtual_text = false;
          signs.severity.min = mkLuaInline "vim.diagnostic.severity.WARN";
        };
        nvim-lint.enable = true;
      };

      autocomplete.blink-cmp = {
        enable = true;
        friendly-snippets.enable = true;
        mappings = {
          next = "<C-j>";
          previous = "<C-k>";
          confirm = "<CR>";
        };
        setupOpts = {
          completion = {
            list.selection.preselect = false;
            documentation.auto_show = true;
            trigger.show_on_insert = true;
          };
          signature.enabled = false;
        };
      };
      snippets.luasnip.enable = true;

      formatter.conform-nvim = {
        enable = true;
        setupOpts = {
          # sqlfluff regularly takes 300-500ms; the old config allowed 3s.
          format_on_save = {
            lsp_format = "fallback";
            timeout_ms = 3000;
          };
          formatters.stylua.prepend_args = [
            "--column-width"
            "80"
          ];
        };
      };

      debugger.nvim-dap = {
        enable = true;
        ui.enable = true;
      };

      keymaps = [
        (map "n" "<C-d>" "<C-d>zz" "Half page down, centred")
        (map "n" "<C-u>" "<C-u>zz" "Half page up, centred")
        (map "n" "n" "nzzzv" "Next match, centred")
        (map "n" "N" "Nzzzv" "Previous match, centred")
        (map "n" "<leader>e" "<cmd>NvimTreeToggle<CR>" "Toggle file tree")
        (map "n" "<leader>bd" ":bd!<CR>" "Force close buffer")
        (map "v" "J" ":m '>+1<CR>gv=gv" "Move selection down")
        (map "v" "K" ":m '<-2<CR>gv=gv" "Move selection up")
        (map "n" "<leader>w" "<cmd>write<CR>" "Save")
        (map "n" "<leader>q" "<cmd>quit<CR>" "Quit window")

        (map "t" "<C-:>" "<C-\\><C-n>q:$a" "Exit terminal, command-line window")
        (map "n" "<C-;>" ":" "Command mode")
        (map "v" "<C-;>" ":" "Command mode (visual)")
        (map "t" "<C-;>" "<C-\\><C-n>:" "Exit terminal, command mode")

        (map [ "n" "t" ] "<C-M-k>" "<cmd>bp<CR>" "Buffer previous")
        (map [ "n" "t" ] "<C-M-j>" "<cmd>bn<CR>" "Buffer next")

        (map "n" "<C-S-h>" "<C-w>H" "Move window left")
        (map "n" "<C-S-l>" "<C-w>L" "Move window right")
        (map "n" "<C-S-k>" "<C-w>K" "Move window top")
        (map "n" "<C-S-j>" "<C-w>J" "Move window bottom")
        (map "t" "<C-S-h>" "<C-\\><C-n><C-w>H" "Move window left (terminal)")
        (map "t" "<C-S-l>" "<C-\\><C-n><C-w>L" "Move window right (terminal)")
        (map "t" "<C-S-k>" "<C-\\><C-n><C-w>K" "Move window top (terminal)")
        (map "t" "<C-S-j>" "<C-\\><C-n><C-w>J" "Move window bottom (terminal)")

        (map "n" "<C-h>" "<C-w>h" "Left split")
        (map "n" "<C-j>" "<C-w>j" "Below split")
        (map "n" "<C-k>" "<C-w>k" "Above split")
        (map "n" "<C-l>" "<C-w>l" "Right split")
        (map "t" "<C-h>" "<C-\\><C-n><C-w>h" "Left split (terminal)")
        (map "t" "<C-j>" "<C-\\><C-n><C-w>j" "Below split (terminal)")
        (map "t" "<C-k>" "<C-\\><C-n><C-w>k" "Above split (terminal)")
        (map "t" "<C-l>" "<C-\\><C-n><C-w>l" "Right split (terminal)")

        ((map "n" "<leader>/" "gcc" "Toggle comment line") // { noremap = false; })
        ((map "x" "<leader>/" "gc" "Toggle comment block") // { noremap = false; })

        (luaMap "n" "<leader>ff" "function() Snacks.picker.files() end" "Find files")
        (luaMap "n" "<leader>fg" "function() Snacks.picker.grep() end" "Live grep")
        (luaMap "n" "<leader>fb" "function() Snacks.picker.buffers() end" "Buffers")
        (luaMap "n" "<leader>fh" "function() Snacks.picker.help() end" "Help tags")
        (luaMap "n" "<leader>re" "function() Snacks.picker.registers() end" "Registers")
        (luaMap "n" "<leader>fc" "function() Snacks.picker.git_log() end" "Git commits")
        (luaMap "n" "<leader>ws" "function() Snacks.picker.lsp_workspace_symbols() end" "Workspace symbols")
        (luaMap "n" "<leader>nh" "function() Snacks.notifier.show_history() end" "Notification history")
        (luaMap "n" "<leader>nx" "function() Snacks.notifier.hide() end" "Dismiss notifications")
        (luaMap "n" "<leader>ft" "function() Snacks.picker.todo_comments() end" "Find todo comments")

        (map "n" "<leader>gs" "<cmd>Git<cr>" "Git status")
        (map "n" "<leader>gb" "<cmd>Git blame<cr>" "Git blame")
        (map "n" "<leader>gd" "<cmd>Gdiffsplit<cr>" "Git diff")
        (map "n" "<leader>gl" "<cmd>Git l<cr>" "Git log (graph)")
        (map "n" "<leader>tb" "<cmd>Gitsigns toggle_current_line_blame<CR>" "Toggle git blame")
        (map "n" "<leader>u" "<cmd>UndotreeToggle<CR>" "Toggle undotree")
        (luaMap "n" "<leader>t" ''
          function()
            require("toggleterm.terminal").Terminal:new({ direction = "horizontal", hidden = true, id = 1 }):toggle()
          end
        '' "Toggle bottom terminal")
        (map "n" "<leader>f"
          "<cmd>lua require('conform').format({ async = true, lsp_format = 'fallback' })<CR>"
          "Format buffer"
        )

        (luaMap "n" "<leader>k" "function() require('neogen').generate() end" "Generate docstring")

        # DAP
        (luaMap "n" "<leader>xb" "function() require('dap').toggle_breakpoint() end" "Toggle breakpoint")
        (luaMap "n" "<leader>xc" "function() require('dap').continue() end" "Continue")
        (luaMap "n" "<leader>xo" "function() require('dap').step_over() end" "Step over")
        (luaMap "n" "<leader>xi" "function() require('dap').step_into() end" "Step into")
        (luaMap "n" "<leader>xO" "function() require('dap').step_out() end" "Step out")
        (luaMap "n" "<leader>xq" "function() require('dap').terminate() end" "Terminate")
        (luaMap "n" "<leader>xu" "function() require('dapui').toggle() end" "Toggle DAP UI")
      ]
      ++ lib.optionals (languages.java.enable || languages.csharp.enable) [
        (luaMap "n" "<leader>nf" "function() require('new_file').new_file() end" "New Java/C# type")
        (luaMap "n" "<leader>nd" "function() require('new_file').new_dir() end"
          "New Java package / C# folder"
        )
      ];

      autocmds =
        let
          ft = pattern: shiftwidth: {
            event = [ "BufEnter" ];
            inherit pattern;
            desc = "Indent width ${toString shiftwidth}";
            callback = mkLuaInline ''
              function()
                vim.opt_local.shiftwidth = ${toString shiftwidth}
                vim.opt_local.tabstop = ${toString shiftwidth}
              end
            '';
          };
        in
        [
          (ft [
            "*.asm"
            "*.c"
            "*.cpp"
            "*.cs"
            "*.csx"
            "*.go"
            "*.h"
            "*.hpp"
            "*.java"
            "*.js"
            "*.jsx"
            "*.kdl"
            "*.md"
            "*.ps1"
            "*.py"
            "*.r"
            "*.rs"
            "*.s"
            "*.sh"
            "*.ts"
            "*.tsx"
            "*.zig"
            "*.sql"
          ] 4)
          (ft [
            "*.css"
            "*.hs"
            "*.html"
            "*.ipynb"
            "*.json"
            "*.lua"
            "*.nix"
            "*.rb"
            "*.svelte"
            "*.xml"
          ] 2)
          {
            event = [ "BufEnter" ];
            pattern = [
              "*.cs"
              "*.csx"
              "*.py"
              "*.js"
              "*.jsx"
              "*.ts"
              "*.tsx"
            ];
            desc = "Spaces, not tabs (neogen emits literal tabs otherwise)";
            callback = mkLuaInline "function() vim.opt_local.expandtab = true end";
          }
          {
            event = [ "BufWinEnter" ];
            pattern = [
              "*.md"
              "*.txt"
              "*.tex"
            ];
            desc = "No wrap in prose";
            callback = mkLuaInline "function() vim.opt_local.wrap = false end";
          }
          {
            event = [ "BufWritePre" ];
            pattern = [ "*.md" ];
            desc = "Realign markdown tables";
            callback = mkLuaInline ''
              function()
                if vim.fn.exists(":TableRealign") == 1 then vim.cmd("TableRealign") end
              end
            '';
          }
        ];

      extraPlugins = {
        # BufWritePre realign lives in `autocmds` above.
        table-nvim = {
          package = fromInput "table-nvim" inputs.plugin-table-nvim;
          setup = "require('table-nvim').setup({})";
        };
        kitehost.package = fromInput "kitehost-nvim" inputs.plugin-kitehost;
        mdkite = {
          package = fromInput "mdkite-nvim" inputs.plugin-mdkite;
          after = [ "kitehost" ];
          setup = ''
            require("mdkite").setup(${
              lib.generators.toLua { } {
                instance_mode = "takeover"; # "takeover" or "multi"
                port = 0; # 0 = auto (8421 for takeover, OS-assigned for multi)
                open_browser = true;
                content_name = "content.md";
                index_name = "index.html";
                workspace_dir = null; # nil = auto
                overwrite_index_on_start = true;
                auto_refresh = true;
                auto_refresh_events = [
                  "InsertLeave"
                  "TextChanged"
                  "TextChangedI"
                  "BufWritePost"
                ];
                debounce_ms = 300;
                notify_on_refresh = false;
                mermaid_renderer = "js"; # "js" (mermaid.js) or "rust" (mmdr CLI)
                scroll_sync = true; # browser follows cursor position
              }
            })
          '';
        };
        blink-cmp-latex.package = pkgs.vimPlugins.blink-cmp-latex;
      };

      utility.leetcode-nvim = {
        enable = true;
        setupOpts = {
          lang = "java";
          picker.provider = "snacks-picker";
        };
      };

      lsp.servers.lua-language-server.settings.Lua = {
        completion.callSnippet = "Replace";
        diagnostics.globals = [ "vim" ];
        workspace.checkThirdParty = false;
        runtime.version = "LuaJIT";
      };

      languages.lua = {
        enable = true;
        extensions.lazydev.enable = true;
      };

      autocomplete.blink-cmp.setupOpts.sources = {
        per_filetype.markdown = [
          "latex"
          "lsp"
          "snippets"
          "buffer"
          "path"
        ];
        providers.latex = {
          name = "Latex";
          module = "blink-cmp-latex";
          opts.insert_command = false;
        };
      };

      luaConfigRC.homebrew-path = inputs.nvf.lib.nvim.dag.entryAfter [ "theme" ] ''
        vim.env.PATH = vim.env.PATH .. ":/opt/homebrew/bin"
      '';
    };
  };
}
