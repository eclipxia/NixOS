{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.myConfig.apps.neovim.languages.csharp;
in
{
  options.myConfig.apps.neovim.languages.csharp.enable = lib.mkEnableOption "C# support in Neovim";

  config = lib.mkIf (config.myConfig.apps.neovim.enable && cfg.enable) {
    programs.nvf.settings.vim = {
      languages.csharp = {
        enable = true;
        lsp.servers = [ "roslyn-ls" ];
        extensions.roslyn-nvim.enable = true;
      };

      formatter.conform-nvim.setupOpts.formatters_by_ft.cs = [ "lsp_format" ];

      extraPackages = [
        pkgs.csharpier
        pkgs.netcoredbg
        pkgs.dotnet-sdk
      ];

      debugger.nvim-dap.sources.coreclr = ''
        dap.adapters.coreclr = {
          type = "executable",
          command = "${lib.getExe pkgs.netcoredbg}",
          args = { "--interpreter=vscode" },
        }
        dap.configurations.cs = {
          {
            type = "coreclr",
            name = "Launch build (dotnet)",
            request = "launch",
            program = function()
              return vim.fn.input("Path to dll: ", vim.fn.getcwd() .. "/bin/Debug/", "file")
            end,
          },
        }
      '';

      luaConfigRC.csharp = inputs.nvf.lib.nvim.dag.entryAnywhere ''
        require("roslyn_setup").setup()
        do
          local map = {
            xmlDocCommentName = "@tag", xmlDocCommentAttributeName = "@tag.attribute",
            xmlDocCommentAttributeValue = "@string", xmlDocCommentAttributeQuotes = "@string",
            xmlDocCommentDelimiter = "@tag.delimiter", xmlDocCommentText = "@comment",
            xmlDocCommentComment = "@comment", xmlDocCommentCDataSection = "@string",
            xmlDocCommentEntityReference = "@constant",
            xmlDocCommentProcessingInstruction = "@keyword",
          }
          local function link()
            for tok, target in pairs(map) do
              vim.api.nvim_set_hl(0, "@lsp.type." .. tok .. ".cs", { link = target })
            end
            vim.api.nvim_set_hl(0, "@lsp.type.xmlDocCommentName.cs", { link = "Type" })
            vim.api.nvim_set_hl(0, "@lsp.type.xmlDocCommentAttributeName.cs", { link = "Special" })
            vim.api.nvim_set_hl(0, "@lsp.type.xmlDocCommentDelimiter.cs", { link = "Comment" })
          end
          link()
          vim.api.nvim_create_autocmd("ColorScheme", { callback = link })

          vim.api.nvim_create_user_command("DotnetSlnAdd", function()
            local csproj = vim.fs.find(function(n) return n:match("%.csproj$") end,
              { upward = true, path = vim.fn.expand("%:p:h") })[1]
            if not csproj then return vim.notify("No .csproj found", vim.log.levels.ERROR) end
            local sln = vim.fs.find(function(n) return n:match("%.slnx?$") end,
              { upward = true, path = vim.fn.fnamemodify(csproj, ":h") })[1]
            if not sln then return vim.notify("No .sln/.slnx found", vim.log.levels.ERROR) end
            vim.system({ "dotnet", "sln", sln, "add", csproj }, { text = true }, function(res)
              vim.schedule(function()
                if res.code == 0 then
                  vim.notify(("Added %s to %s"):format(vim.fs.basename(csproj), vim.fs.basename(sln)))
                else
                  vim.notify(res.stderr or "dotnet sln add failed", vim.log.levels.ERROR)
                end
              end)
            end)
          end, { desc = "Add current project's .csproj to the nearest .slnx/.sln" })
        end
      '';
    };
  };
}
