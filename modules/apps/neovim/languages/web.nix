# HTML / CSS / TypeScript / Tailwind / Emmet + prettierd, eslint_d, ts-autotag.
{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.myConfig.apps.neovim.languages.web;
in
{
  options.myConfig.apps.neovim.languages.web.enable =
    lib.mkEnableOption "Web (HTML/CSS/TS) support in Neovim";

  config = lib.mkIf (config.myConfig.apps.neovim.enable && cfg.enable) {
    programs.nvf.settings.vim = {
      languages = {
        html = {
          enable = true;
          lsp.servers = [ "emmet-ls" ];
          format.type = [ "prettier" ];
          treesitter.autotagHtml = true; # ts-autotag equivalent
        };
        css = {
          enable = true;
          lsp.servers = [ "vscode-css-language-server" ];
        };
        typescript = {
          enable = true;
          lsp.enable = false; # vtsls preset below, never both
          format.type = [ "prettier" ];
          extraDiagnostics = {
            enable = true;
            types = [ "eslint_d" ];
          };
        };
        markdown = {
          enable = true;
          extensions.markview-nvim = {
            enable = true;
            setupOpts = {
              preview = {
                enable = false;
                filetypes = [
                  "markdown"
                  "rmd"
                  "quarto"
                ];
              };
              markdown.headings = lib.generators.mkLuaInline ''require("markview.presets").headings.glow'';
            };
          };
        };
      };

      # CSS/HTML tooling the original pulled in through Mason.
      extraPackages = [
        pkgs.prettier
        pkgs.xmlformat
        pkgs.eslint_d
      ];

      # `<link>`-aware class completion (html-class-source.lua lives in runtime/).
      autocomplete.blink-cmp.setupOpts.sources = {
        per_filetype.css = [
          "html_classes"
          "lsp"
          "snippets"
          "buffer"
          "path"
        ];
        providers.html_classes = {
          name = "HTML";
          module = "html-class-source";
        };
      };

      lsp.servers.cssls.settings =
        let
          lint.unknownAtRules = "ignore"; # @tailwind / @apply
        in
        {
          css = { inherit lint; };
          scss = { inherit lint; };
          less = { inherit lint; };
        };

      extraPlugins.nvim-html-css = {
        package = pkgs.vimUtils.buildVimPlugin {
          pname = "nvim-html-css";
          version = "git";
          src = inputs.plugin-html-css;
          doCheck = false;
        };
        setup = ''
          require("html-css").setup({
            enable_on = { "html", "htmldjango", "jsx", "tsx", "svelte", "vue", "php", "astro", "templ" },
            style_sheets = { "https://cdn.jsdelivr.net/npm/bootstrap@5.3.8/dist/css/bootstrap.min.css" },
          })
        '';
      };

      formatter.conform-nvim.setupOpts.formatters_by_ft.xml = [ "xmlformat" ];

      lsp.presets.tailwindcss-language-server.enable = true;
      lsp.presets.vtsls.enable = true;

      lsp.servers.vtsls.filetypes = [
        "javascript"
        "javascriptreact"
        "typescript"
        "typescriptreact"
      ];

      lsp.servers.vtsls.settings = {
        vtsls.autoUseWorkspaceTsdk = true;
        typescript.inlayHints = {
          parameterNames.enabled = "all";
          parameterTypes.enabled = true;
          variableTypes = {
            enabled = true;
            suppressWhenTypeMatchesName = false;
          };
          propertyDeclarationTypes.enabled = true;
          functionLikeReturnTypes.enabled = true;
          enumMemberValues.enabled = true;
        };
      };

    };
  };
}
