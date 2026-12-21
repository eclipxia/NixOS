{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.myConfig.apps.editors.neovim.languages.csharp;
  # roslyn.nvim client config + stale-daemon auto-recovery.
  roslynSetup = ''
    -- set while an auto-recovery (kill stale daemon + restart client) is in
    -- flight, so a server that keeps failing doesn't loop; see on_exit.
    local recovering = false

    -- client ids we've already announced, so the "attached to <sln>" message
    -- fires once per server and not once per C# buffer; cleared in on_exit.
    local announced = {}

    		vim.lsp.config("roslyn", {
    			settings = {
    				["csharp|inlay_hints"] = {
    					csharp_enable_inlay_hints_for_parameters = true,
    					csharp_enable_inlay_hints_for_literal_parameters = true,
    					csharp_enable_inlay_hints_for_indexer_parameters = true,
    					csharp_enable_inlay_hints_for_object_creation_parameters = true,
    					csharp_enable_inlay_hints_for_other_parameters = true,
    				},
    			},
    			on_attach = function(client, bufnr)
    				recovering = false

    				if not announced[client.id] then
    					announced[client.id] = true
    					-- store holds the .sln/.slnx roslyn.nvim picked in solution
    					-- mode; it's empty in project (.csproj) mode, where root_dir
    					-- is the project directory.
    					local sln = require("roslyn.store").get(client.id)
    					vim.notify(
    						sln and ("Attached -- solution " .. vim.fs.basename(sln))
    							or ("Attached -- project " .. vim.fs.basename(client.config.root_dir or "?")),
    						vim.log.levels.INFO,
    						{ title = "roslyn.nvim" }
    					)
    				end
    			end,
    			on_exit = function(code, signal, client_id)
    				announced[client_id] = nil

    				-- code=1/signal=0 is roslyn-language-server's signature for
    				-- "couldn't attach to the shared workspace daemon" -- almost
    				-- always another Neovim session already holding this same
    				-- project's Roslyn workspace, not a config problem.
    				--
    				-- There is exactly ONE Microsoft.CodeAnalysis.LanguageServer
    				-- --daemon process per machine, shared by every C# project you
    				-- have open -- not per-project -- so killing it also drops Roslyn
    				-- for any other session attached to it. They recover the same way
    				-- this session is about to: the next attach spawns a fresh daemon.
    				--
    				-- recovering guards against a kill/restart loop when the real
    				-- cause isn't a stale daemon; on_attach clears it, so a genuine
    				-- duplicate later in the session still gets one auto-recovery.
    				if code ~= 1 or signal ~= 0 then
    					return
    				end
    				if recovering then
    					vim.schedule(function()
    						vim.notify(
    							"Roslyn server still exits immediately (code 1, signal 0) after "
    								.. "killing the shared daemon. Check :LspLog.",
    							vim.log.levels.WARN,
    							{ title = "roslyn.nvim" }
    						)
    					end)
    					return
    				end
    				recovering = true

    				local kill = vim.fn.has("win32") == 1
    						and { "taskkill", "/F", "/IM", "Microsoft.CodeAnalysis.LanguageServer.exe" }
    					or { "pkill", "-f", "CodeAnalysis.LanguageServer.*--daemon" }

    				vim.system(kill, {}, function()
    					-- pkill returns once the signal is sent, not once the daemon is
    					-- gone; give it a moment to exit and release the workspace
    					-- before a new client tries to claim it. Bump if it still races.
    					vim.defer_fn(function()
    						-- Re-fire the FileType autocmd nvim.lsp.enable installed,
    						-- which is what starts/attaches the client. A second
    						-- vim.lsp.enable("roslyn") does NOT do it: it only
    						-- doautoall's, which skips these buffers (verified).
    						-- The first buffer starts the client; the rest resolve to
    						-- the same root_dir and just attach to it.
    						for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    							local ft = vim.bo[buf].filetype
    							if ft == "cs" or ft == "razor" then
    								vim.api.nvim_exec_autocmds("FileType", {
    									buffer = buf,
    									group = "nvim.lsp.enable",
    									modeline = false,
    								})
    							end
    						end
    					end, 500)
    				end)
    			end,
    		})

    		vim.api.nvim_create_autocmd("FileType", {
    			pattern = "cs",
    			callback = function(args)
    				vim.lsp.inlay_hint.enable(true, { bufnr = args.buf })
    			end,
    		})
  '';
  csSnippets = pkgs.writeTextDir "cs.lua" ''
    local ls = require("luasnip")
    local s = ls.snippet
    local i = ls.insert_node
    local f = ls.function_node
    local rep = require("luasnip.extras").rep
    local fmt = require("luasnip.extras.fmt").fmt

    local function cs_namespace()
    	local file_dir = vim.fn.expand("%:p:h")
    	local csproj = vim.fs.find(function(name)
    		return name:match("%.csproj$")
    	end, { path = file_dir, upward = true })[1]

    	-- No .csproj found: fall back to path relative to cwd
    	if not csproj then
    		local rel = vim.fn.expand("%:.:h")
    		if rel == "." or rel == "" then
    			return vim.fn.fnamemodify(vim.fn.getcwd(), ":t")
    		end
    		return (rel:gsub("[/\\]", "."))
    	end

    	local root = vim.fs.dirname(csproj)
    	local ns = vim.fn.fnamemodify(csproj, ":t:r") -- project name
    	local rel = file_dir:sub(#root + 2) -- path below the project root
    	if rel ~= "" then
    		ns = ns .. "." .. (rel:gsub("[/\\]", "."))
    	end
    	return ns
    end

    return {
    	s(
    		"newfile",
    		fmt(
    			[[
    namespace {};

    public class {}
    {{
        {}
    }}
    ]],
    			{
    				f(cs_namespace),
    				f(function()
    					return vim.fn.expand("%:t:r")
    				end),
    				i(1),
    			}
    		)
    	),
    	s(
    		"builder",
    		fmt(
    			[[
    public {} With{}({} {})
    {{
        this.{} = {};
        return this;
    }}
    ]],
    			{ i(1, "Builder"), i(2, "Prop"), i(3, "Type"), i(4, "value"), i(5, "field"), rep(4) }
    		)
    	),
    }
  '';
in
{
  options.myConfig.apps.editors.neovim.languages.csharp.enable =
    lib.mkEnableOption "C# support in Neovim";

  config = lib.mkIf (config.myConfig.apps.editors.neovim.enable && cfg.enable) {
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
        ${roslynSetup}
        require('luasnip.loaders.from_lua').lazy_load({ paths = '${csSnippets}' })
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
