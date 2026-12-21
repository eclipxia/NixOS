# Editor behaviour with no dedicated nvf option, expressed through nvf's
# autocmds / globals / highlight / luaConfigRC. Nothing here reads files from
# disk: every piece of Lua lives in this tree as a Nix string.
{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.myConfig.apps.editors.neovim;
  inherit (lib.generators) mkLuaInline toLua;
  inherit (inputs.nvf.lib.nvim.dag) entryAnywhere;

  neogenSetup = ''
    		local author = vim.trim(vim.fn.system("git config user.name"))
    		if author == "" then
    			author = "Your Name"
    		end
    		local author_line = " * @author " .. author

    		-- JSDoc: put "func" in this list too if you also want it on functions/methods.
    		local js_author_types = { "class" }

    		local jsdoc = vim.deepcopy(require("neogen.templates.jsdoc"))
    		for idx = #jsdoc, 1, -1 do
    			local e = jsdoc[idx]
    			if
    				e[2] == " */"
    				and e[3]
    				and e[3].type
    				and vim.tbl_contains(e[3].type, "func")
    				and not e[3].no_results
    			then
    				-- Normal doc block: @author goes just before the closing line.
    				table.insert(jsdoc, idx, { nil, author_line, { type = js_author_types } })
    			elseif e[2] == "/** $1 */" then
    				-- Empty doc block: keep the normal one-liner for types without @author,
    				-- and use a multi-line block only for the types that get it.
    				local plain = vim.tbl_filter(function(t)
    					return not vim.tbl_contains(js_author_types, t)
    				end, e[3].type)
    				local o = { no_results = true, type = js_author_types }
    				local replacement = {}
    				if #plain > 0 then
    					table.insert(replacement, { nil, "/** $1 */", { no_results = true, type = plain } })
    				end
    				vim.list_extend(replacement, {
    					{ nil, "/**", o },
    					{ nil, " * $1", o },
    					{ nil, author_line, o },
    					{ nil, " */", o },
    				})
    				table.remove(jsdoc, idx)
    				for k, ent in ipairs(replacement) do
    					table.insert(jsdoc, idx + k - 1, ent)
    				end
    			end
    		end

    		-- Extra JSDoc tags neogen lacks: @enum (object/Object.freeze consts) and @type (other consts).
    		for idx = #jsdoc, 1, -1 do
    			local e = jsdoc[idx]
    			if
    				e[2] == " */"
    				and e[3]
    				and e[3].type
    				and vim.tbl_contains(e[3].type, "func")
    				and not e[3].no_results
    			then
    				table.insert(jsdoc, idx, { "const", " * @type {$1}", { type = { "func" } } })
    				table.insert(jsdoc, idx, { "enum", " * @enum {$1}", { type = { "func" } } })
    				break
    			end
    		end

    		-- Wrap neogen's func extractors so declarations that aren't functions
    		-- (`const X = Object.freeze({...})`, `const n = 1`) yield enum/const data.
    		local base_func = require("neogen.configurations.javascript").data.func
    		local fn_types =
    			{ arrow_function = 1, function_expression = 1, ["function"] = 1, generator_function = 1 }
    		local function wrap(key)
    			local out = {}
    			for idx, v in pairs(base_func[key]) do
    				out[idx] = {
    					extract = function(node)
    						local decl = node:type() == "variable_declarator" and node or node:named_child(0)
    						local val = decl and decl:type() == "variable_declarator" and decl:field("value")[1]
    						if val and not fn_types[val:type()] then
    							local txt = vim.treesitter.get_node_text(val, 0)
    							if val:type() == "object" or txt:match("^Object%.freeze") then
    								return { enum = { "" } }
    							end
    							return { const = { "" } }
    						end
    						return v.extract(node)
    					end,
    				}
    			end
    			return out
    		end

    		-- Javadoc: @author is only valid on types, so classes only.
    		local javadoc = vim.deepcopy(require("neogen.templates.javadoc"))
    		for idx = #javadoc, 1, -1 do
    			local e = javadoc[idx]
    			if e[2] == " */" then
    				local opts = { type = { "class" }, no_results = e[3] and e[3].no_results or nil }
    				table.insert(javadoc, idx, { nil, author_line, opts })
    			end
    		end

    		local i = require("neogen.types.template").item
    		require("neogen").setup({
    			languages = {
    				python = {
    					template = {
    						annotation_convention = "google_docstrings",
    					},
    				},
    				cs = {
    					template = {
    						annotation_convention = "xmldoc",
    					},
    				},

    				java = {
    					template = {
    						annotation_convention = "javadoc",
    						javadoc = javadoc,
    					},
    					-- neogen's Java config lacks enums and @interface annotations.
    					parent = {
    						class = {
    							"class_declaration",
    							"interface_declaration",
    							"record_declaration",
    							"enum_declaration",
    							"annotation_type_declaration",
    						},
    					},
    					data = {
    						class = {
    							["enum_declaration|annotation_type_declaration"] = {
    								["0"] = {
    									extract = function()
    										return { [require("neogen.types.template").item.ClassName] = { "" } }
    									end,
    								},
    							},
    						},
    					},
    				},

    				-- neogen's JS locator returns the export_statement for
    				-- `export class`, but the JS config only knows the
    				-- class_declaration, so granulator crashed on nil data.
    				-- (Also: `js` isn't a filetype; javascript is.)
    				javascript = {
    					template = {
    						annotation_convention = "jsdoc",
    						jsdoc = jsdoc,
    					},
    					-- Each node type must belong to ONE neogen type: its reverse
    					-- map is last-wins, so shared types picked func/class/type at random.
    					parent = {
    						class = { "class_declaration", "export_statement" },
    						type = { "__none__" },
    					},
    					data = {
    						func = {
    							["lexical_declaration"] = wrap("lexical_declaration"),
    							["expression_statement|variable_declaration"] = wrap(
    								"expression_statement|variable_declaration"
    							),
    						},
    						class = {
    							["export_statement"] = {
    								["0"] = {
    									extract = function(_)
    										return { [require("neogen.types.template").item.ClassName] = { "" } }
    									end,
    								},
    							},
    						},
    					},
    				},

    				typescript = {
    					template = {
    						annotation_convention = "tsdoc",
    					},
    				},
    			},
    		})
  '';
in
{
  config = lib.mkIf cfg.enable {
    programs.nvf.settings.vim = {
      globals = {
        neovide_hide_titlebar = true;
        neovide_macos_simple_fullscreen = true;
        neovide_position_animation_length = 0;
        neovide_cursor_animation_length = 0.0;
        neovide_cursor_trail_size = 0;
        neovide_cursor_animate_in_insert_mode = false;
        neovide_cursor_animate_command_line = false;
        neovide_scroll_animation_far_lines = 0;
        neovide_scroll_animation_length = 0.0;
        neovide_scale_factor = 1.3;
      };

      highlight = {
        Normal.bg = "none";
        NormalFloat.bg = "none";
      };

      autocmds = [
        {
          event = [ "LspAttach" ];
          desc = "LSP keymaps (Snacks pickers, diagnostics, inlay hints)";
          callback = mkLuaInline ''
            function(ev)
            					local keymap = vim.keymap
            					local opts = { buffer = ev.buf, silent = true }
            					local set = function(mode, keys, cmd, desc)
            						opts.desc = desc
            						keymap.set(mode, keys, cmd, opts)
            					end

            					-- jdtls (lua/plugins/java.lua) is itself an LSP client, so it
            					-- triggers this autocmd too. It sets its own K/gd/<leader>ca/
            					-- <leader>rn with jdtls-aware commands; skip those here so the
            					-- two attach hooks don't clobber each other and which-key shows
            					-- only the java-nvim binds on java buffers.
            					local client = vim.lsp.get_client_by_id(ev.data.client_id)
            					local is_jdtls = client and client.name == "jdtls"

            					set("n", "gR", function()
            						Snacks.picker.lsp_references()
            					end, "Show LSP references")
            					set("n", "gD", vim.lsp.buf.declaration, "Go to declaration")
            					if not is_jdtls then
            						set("n", "gd", function()
            							Snacks.picker.lsp_definitions()
            						end, "Show LSP definitions")
            					end
            					set("n", "gi", function()
            						Snacks.picker.lsp_implementations()
            					end, "Show LSP implementations")
            					set("n", "gt", function()
            						Snacks.picker.lsp_type_definitions()
            					end, "Show LSP type definitions")
            					if not is_jdtls then
            						set({ "n", "v" }, "<leader>ca", vim.lsp.buf.code_action, "See available code actions")
            						set("n", "<leader>rn", vim.lsp.buf.rename, "Smart rename")
            						-- Same "source.organizeImports" action in every language
            						-- (pyright/ruff, vtsls, rust-analyzer, gopls, ...); jdtls has its own.
            						set("n", "<leader>oi", function()
            							vim.lsp.buf.code_action({
            								context = { only = { "source.organizeImports" }, diagnostics = {} },
            								apply = true,
            							})
            						end, "Organize imports")
            					end
            					-- "Fix all" in one keypress (ruff, eslint, vtsls, ...): applies
            					-- source.fixAll when a server offers it, no-op otherwise.
            					set("n", "<leader>cF", function()
            						vim.lsp.buf.code_action({
            							context = { only = { "source.fixAll" }, diagnostics = {} },
            							apply = true,
            						})
            					end, "Fix all (source.fixAll)")
            					set("n", "<leader>D", function()
            						Snacks.picker.diagnostics_buffer()
            					end, "Show buffer diagnostics")
            					set("n", "<leader>d", vim.diagnostic.open_float, "Show line diagnostics")
            					set("n", "[d", function()
            						vim.diagnostic.jump({ count = -1, float = true })
            					end, "Go to previous diagnostic")
            					set("n", "]d", function()
            						vim.diagnostic.jump({ count = 1, float = true })
            					end, "Go to next diagnostic")
            					if not is_jdtls then
            						set("n", "K", vim.lsp.buf.hover, "Show documentation")
            					end
            					set("n", "<leader>rs", ":LspRestart<CR>", "Restart LSP")

            					if client and client:supports_method("textDocument/inlayHint") then
            						vim.lsp.inlay_hint.enable(true, { bufnr = ev.buf })
            					end
            				end
          '';
        }
        {
          event = [ "InsertEnter" ];
          desc = "Inlay hints shift text as you type over them: hide in insert mode";
          callback = mkLuaInline "function(ev) vim.lsp.inlay_hint.enable(false, { bufnr = ev.buf }) end";
        }
        {
          event = [ "InsertLeave" ];
          desc = "Restore inlay hints on return to normal mode";
          callback = mkLuaInline ''
            function(ev)
              for _, client in ipairs(vim.lsp.get_clients({ bufnr = ev.buf })) do
                if client:supports_method("textDocument/inlayHint") then
                  vim.lsp.inlay_hint.enable(true, { bufnr = ev.buf })
                  break
                end
              end
            end
          '';
        }

        # Huge files (e.g. an 83MB SQL dump) freeze nvim: sqls re-tokenizes the
        # whole buffer on every change, treesitter/syntax re-parse it. Skip them
        # above 1MB.
        {
          event = [ "BufReadPre" ];
          desc = "Flag files over 1MB and turn the expensive features off";
          callback = mkLuaInline ''
            function(ev)
              local stat = vim.uv.fs_stat(vim.api.nvim_buf_get_name(ev.buf))
              if stat and stat.size > 1024 * 1024 then
                vim.b[ev.buf].bigfile = true
                vim.opt_local.syntax = "off"
                vim.opt_local.foldmethod = "manual"
                vim.opt_local.swapfile = false
                vim.opt_local.undolevels = -1
              end
            end
          '';
        }
        {
          event = [ "LspAttach" ];
          desc = "No language servers on big files";
          callback = mkLuaInline ''
            function(ev)
              if vim.b[ev.buf].bigfile then
                vim.schedule(function()
                  vim.lsp.buf_detach_client(ev.buf, ev.data.client_id)
                end)
              end
            end
          '';
        }
        {
          event = [ "FileType" ];
          desc = "No treesitter on big files";
          callback = mkLuaInline ''
            function(ev)
              if vim.b[ev.buf].bigfile then vim.treesitter.stop(ev.buf) end
            end
          '';
        }

        # Global `spell = true` cost 36.8ms of startup (the fr spellfile alone
        # is ~32ms), so spell checking is switched on only where prose lives.
        {
          event = [ "FileType" ];
          pattern = [
            "markdown"
            "text"
            "gitcommit"
            "tex"
            "rst"
          ];
          desc = "Spell checking in prose";
          callback = mkLuaInline "function() vim.opt_local.spell = true end";
        }

        {
          event = [ "VimLeavePre" ];
          desc = "Don't leave language servers (e.g. a stuck sqls) running after exit";
          callback = mkLuaInline ''
            function()
              for _, c in ipairs(vim.lsp.get_clients()) do c:stop(true) end
            end
          '';
        }
      ];

      luaConfigRC.behavior = entryAnywhere ''
        if vim.fn.has("linux") == 1 and vim.env.WAYLAND_DISPLAY then
            vim.g.clipboard = {
                name = "wl-clipboard-star-is-clipboard",
                copy = {
                    ["+"] = { "wl-copy", "--type", "text/plain" },
                    ["*"] = { "wl-copy", "--type", "text/plain" },
                },
                paste = {
                    ["+"] = { "wl-paste", "--no-newline" },
                    ["*"] = { "wl-paste", "--no-newline" },
                },
                cache_enabled = 0,
            }
        end

        -- Diagnostic noise gate, TypeScript buffers only: "you declared this and
        -- haven't used it yet", a casing rule, a line-length rule, a complexity
        -- threshold -- none of it is a defect. Every other language keeps its
        -- diagnostics untouched; quiet those in their own project config if they
        -- ever get noisy. Filtered here, in the one place both LSP and nvim-lint
        -- funnel through.
        local diagnostic_noise = {
        	-- unused locals / params / imports / fields, in every tool's phrasing
        	"unused",
        	"never used",
        	"not used",
        	"never read",
        	"not accessed",
        	"dead[_ ]code",
        	"assigned a value but never",
        	"declared but",
        	-- ts 2564: strictPropertyInitialization on class fields
        	"has no initializer and is not definitely assigned",
        	-- class ceremony
        	"docstring",
        	"javadoc",
        	"too%-few%-public%-methods",
        	"protected%-access",
        	"must be private and have accessor",
        	"missing a javadoc",
        	"undocumented",
        	"designed for extension",
        	"utility classes should not have",
        	"hides a field",
        	"should be declared final",
        	-- naming conventions: a linter's taste in casing, not a defect
        	"invalid%-name",
        	"naming convention",
        	"does not match .*pattern",
        	"camelcase",
        	"pascalcase",
        	"snake_case",
        	"should start with",
        	"name does not match",
        	-- formatting: conform owns this, no need to also be nagged about it
        	"line too long",
        	"line%-too%-long",
        	"line is longer than",
        	"exceeds the maximum line length",
        	"trailing whitespace",
        	"trailing%-whitespace",
        	"missing%-final%-newline",
        	"no newline at end of file",
        	"does not end with a newline",
        	"expected indentation",
        	"wrong indentation",
        	"should be on the previous line",
        	"should be separated from previous statement",
        	"missing whitespace",
        	"extra blank line",
        	"missing semicolon",
        	"quotes",
        	"imports are not sorted",
        	"import%-order",
        	"should be sorted",
        	-- complexity metrics: an arbitrary threshold, never a bug
        	"too many",
        	"too%-many",
        	"too complex",
        	"cyclomatic",
        	"cognitive complexity",
        	"is too long",
        	"magic number",
        	"duplicate%-code",
        	-- style preferences dressed up as findings
        	"consider using",
        	"consider%-using",
        	"prefer ",
        	"prefer%-",
        	"can be simplified",
        	"simplify ",
        	"unnecessary",
        	"redundant",
        	"expression body",
        	"use implicit type",
        	"readonly modifier",
        	"can be made static",
        	-- comment chores
        	"todo",
        	"fixme",
        	"hack comment",
        	-- spelling
        	"unknown word",
        	"possible spelling",
        }

        local function is_signal(d)
        	local text = (tostring(d.code or "") .. " " .. (d.message or "")):lower()
        	for _, pattern in ipairs(diagnostic_noise) do
        		if text:find(pattern) then
        			return false
        		end
        	end
        	return true
        end

        local ts_filetypes = { typescript = true, typescriptreact = true }

        -- Wrapping set() rather than vim.diagnostic.config's display handlers, so the
        -- dropped ones are gone from :Telescope diagnostics and ]d too, not just from
        -- the gutter.
        local diagnostic_set = vim.diagnostic.set
        vim.diagnostic.set = function(ns, bufnr, diagnostics, ...)
        	if not ts_filetypes[vim.bo[bufnr].filetype] then
        		return diagnostic_set(ns, bufnr, diagnostics, ...)
        	end
        	return diagnostic_set(ns, bufnr, vim.tbl_filter(is_signal, diagnostics or {}), ...)
        end

        -- Signature help as end-of-line virtual text on the cursor line (replaces
        -- blink's floating window). Only shown while the cursor is inside a call.
        local sig_ns = vim.api.nvim_create_namespace("cursorline_signature")
        local function show_signature()
        	local buf = vim.api.nvim_get_current_buf()
        	vim.api.nvim_buf_clear_namespace(buf, sig_ns, 0, -1)
        	if vim.bo[buf].filetype == "sql" and vim.g.sql_dialect == "tsql" then
        		-- mssql_ls answers signatureHelp with an empty result, so SQL buffers
        		-- use the local parser (lua/sql_signatures.lua) instead of the LSP.
        		local ok, sig = pcall(require("sql_signatures").at_cursor)
        		if ok and sig then
        			local row = vim.api.nvim_win_get_cursor(0)[1] - 1
        			pcall(vim.api.nvim_buf_set_extmark, buf, sig_ns, row, 0, {
        				virt_text = {
        					{ "  ", "Normal" },
        					{ sig.pre, "LspInlayHint" },
        					{ sig.active, "LspSignatureActiveParameter" },
        					{ sig.post, "LspInlayHint" },
        				},
        				virt_text_pos = "eol",
        			})
        		end
        		return
        	end
        	if #vim.lsp.get_clients({ bufnr = buf, method = "textDocument/signatureHelp" }) == 0 then
        		return
        	end
        	local row = vim.api.nvim_win_get_cursor(0)[1] - 1
        	local params = vim.lsp.util.make_position_params(0, "utf-16")
        	vim.lsp.buf_request(buf, "textDocument/signatureHelp", params, function(err, res)
        		vim.api.nvim_buf_clear_namespace(buf, sig_ns, 0, -1)
        		if err or not res or not res.signatures or #res.signatures == 0 then
        			return
        		end
        		if not vim.api.nvim_buf_is_valid(buf) or vim.api.nvim_win_get_cursor(0)[1] - 1 ~= row then
        			return
        		end
        		local sig = res.signatures[(res.activeSignature or 0) + 1]
        		local chunks = { { "  ", "Normal" } }
        		local p = sig.parameters and sig.parameters[(sig.activeParameter or res.activeParameter or 0) + 1]
        		local l = p and p.label
        		if type(l) == "table" then -- [start, end) offsets into sig.label
        			chunks[#chunks + 1] = { sig.label:sub(1, l[1]), "LspInlayHint" }
        			chunks[#chunks + 1] = { sig.label:sub(l[1] + 1, l[2]), "LspSignatureActiveParameter" }
        			chunks[#chunks + 1] = { sig.label:sub(l[2] + 1), "LspInlayHint" }
        		else
        			chunks[#chunks + 1] = { sig.label, "LspInlayHint" }
        		end
        		pcall(
        			vim.api.nvim_buf_set_extmark,
        			buf,
        			sig_ns,
        			row,
        			0,
        			{ virt_text = chunks, virt_text_pos = "eol" }
        		)
        	end)
        end
        vim.api.nvim_create_autocmd({ "CursorMovedI", "CursorMoved" }, { callback = show_signature })
        vim.api.nvim_create_autocmd("InsertLeave", {
        	callback = function(a)
        		vim.api.nvim_buf_clear_namespace(a.buf, sig_ns, 0, -1)
        	end,
        })

        -- :Wnew <branch> [base] — worktree in ../<branch> for a new branch off main/master (or base), pushed upstream, then :cd into it.
        vim.api.nvim_create_user_command("Wnew", function(opts)
        	local branch, base = opts.fargs[1], opts.fargs[2]
        	base = base
        		or (
        			vim.system({ "git", "rev-parse", "--verify", "--quiet", "main" }):wait().code == 0 and "main"
        			or "master"
        		)
        	local path = "../" .. branch
        	local res = vim.system({ "git", "worktree", "add", "-b", branch, path, base }, { text = true }):wait()
        	if res.code ~= 0 then
        		return vim.notify("Wnew: " .. vim.trim(res.stderr or ""), vim.log.levels.ERROR)
        	end
        	local push = vim.system(
        		{ "git", "push", "--set-upstream", "origin", branch },
        		{ text = true, cwd = path }
        	)
        		:wait()
        	if push.code ~= 0 then
        		vim.notify("Wnew: push failed: " .. vim.trim(push.stderr or ""), vim.log.levels.WARN)
        	end
        	vim.cmd.cd(vim.fn.fnameescape(path))
        end, { nargs = "+", desc = "Create a worktree for a new branch off main/master (or a given base)" })
      '';

      extraPlugins = {
        neogen = {
          package = pkgs.vimPlugins.neogen;
          setup = neogenSetup;
        };
        tiny-inline-diagnostic = {
          package = pkgs.vimPlugins.tiny-inline-diagnostic-nvim;
          setup = ''
                    require("tiny-inline-diagnostic").setup(${
                      toLua { } {
                        options = {
                          multilines.enabled = true;
                          severity = [
                            (mkLuaInline "vim.diagnostic.severity.ERROR")
                            (mkLuaInline "vim.diagnostic.severity.WARN")
                          ];
                        };
                      }
                    })

            -- strchars() throws E976 on a line containing a NUL byte (binary files),
            -- which aborts every render. Treat that line as having no inlay hints.
            local extmarks = require("tiny-inline-diagnostic.extmarks")
            local count = extmarks.count_inlay_hints_characters
            extmarks.count_inlay_hints_characters = function(...)
              local ok, n = pcall(count, ...)
              return ok and n or 0
            end
          '';
        };
      };
    };
  };
}
