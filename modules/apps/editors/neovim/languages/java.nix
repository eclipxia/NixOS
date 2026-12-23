# Java through nvim-jdtls (debug/test bundles, refactor maps, per-project JDK).
# The jdtls client config, the override-methods picker and the :Gradle command
# are Lua strings below; store paths are handed to Lua as JSON.
{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.myConfig.apps.editors.neovim.languages.java;
  inherit (lib.generators) mkLuaInline;
  ext = pkgs.vscode-extensions.vscjava;
  preload = name: code: ''
    package.preload["${name}"] = function(...)
    ${code}
    end
  '';

  javaOverride = ''
    -- Replacement for nvim-jdtls' "Override/Implement Methods" prompt.
    --
    -- The stock prompt is a numbered text input. This one is a snacks picker:
    --
    --   * Entries are grouped by the class/interface that declares the method. A
    --     "── Class ──" row is itself pickable and means "every method from it".
    --   * Two shortcuts sit on top:
    --       ★ Implement all required -> every abstract method you must implement
    --       ★ Override all inherited -> every overridable method
    --   * The preview pane shows the exact stub jdtls will generate.
    --
    -- Keys. No Alt (terminal/tmux eat it) and no Ctrl-a (tmux prefix).
    --   In the search box (insert or normal mode):
    --     <CR>   apply the highlighted entry, or everything you marked
    --     <Tab>  mark / unmark the highlighted entry (snacks default)
    --     <C-e>  mark every method currently shown (respects the search filter);
    --            press again to clear
    --     <C-y>  mark only the required methods currently shown
    --     <C-x>  clear all marks
    --   In the list (press <Esc> first, then):
    --     a  mark all shown     r  mark required     x  clear marks
    --
    -- Wired in lua/plugins/java.lua through the client `commands` table, which the
    -- jdtls code action "Override/Implement Methods..." invokes.

    local M = {}

    local function params_of(method)
    	return table.concat(method.parameters or {}, ", ")
    end

    local function key_of(method)
    	return method.bindingKey or (method.declaringClass .. "#" .. method.name .. "(" .. params_of(method) .. ")")
    end

    local function label(method)
    	return string.format("  %s(%s)%s", method.name, params_of(method), method.unimplemented and "  [required]" or "")
    end

    --- Asks jdtls to generate the chosen methods and applies the resulting edit.
    local function apply(client, ctx, methods)
    	if #methods == 0 then
    		vim.notify("No methods selected", vim.log.levels.INFO)
    		return
    	end
    	local params = { context = ctx.params, overridableMethods = methods }
    	client:request("java/addOverridableMethods", params, function(err, edit)
    		if err then
    			vim.notify("Error generating methods: " .. err.message, vim.log.levels.ERROR)
    			return
    		end
    		if edit then
    			vim.lsp.util.apply_workspace_edit(edit, client.offset_encoding or "utf-16")
    		end
    	end, ctx.bufnr)
    end

    --- Pulls the generated source out of a workspace edit, for the preview.
    local function stub_text(edit)
    	local parts = {}
    	local function take(edits)
    		for _, e in ipairs(edits or {}) do
    			table.insert(parts, e.newText)
    		end
    	end
    	for _, edits in pairs(edit.changes or {}) do
    		take(edits)
    	end
    	for _, change in ipairs(edit.documentChanges or {}) do
    		take(change.edits)
    	end
    	local text = table.concat(parts, "\n"):gsub("\r", "")
    	text = text:gsub("^%s*\n", ""):gsub("%s+$", "")
    	return text ~= "" and text or "-- nothing to generate"
    end

    --- Groups methods by declaring class. Classes with required methods come first;
    --- otherwise jdtls' own order is kept.
    local function group(methods)
    	local order, by_class = {}, {}
    	for _, m in ipairs(methods) do
    		local c = m.declaringClass or "?"
    		if not by_class[c] then
    			by_class[c] = { name = c, methods = {}, required = 0 }
    			table.insert(order, by_class[c])
    		end
    		table.insert(by_class[c].methods, m)
    		if m.unimplemented then
    			by_class[c].required = by_class[c].required + 1
    		end
    	end
    	local indexed = {}
    	for i, g in ipairs(order) do
    		indexed[i] = { g = g, i = i }
    	end
    	table.sort(indexed, function(a, b)
    		if (a.g.required > 0) ~= (b.g.required > 0) then
    			return a.g.required > 0
    		end
    		return a.i < b.i
    	end)
    	local out = {}
    	for _, e in ipairs(indexed) do
    		-- Required methods first inside each group too.
    		local req, opt = {}, {}
    		for _, m in ipairs(e.g.methods) do
    			table.insert(m.unimplemented and req or opt, m)
    		end
    		e.g.methods = vim.list_extend(req, opt)
    		table.insert(out, e.g)
    	end
    	return out
    end

    local function pick(client, ctx, methods)
    	local required = vim.tbl_filter(function(m)
    		return m.unimplemented
    	end, methods)
    	local groups = group(methods)

    	local items = {}
    	if #required > 0 then
    		table.insert(items, {
    			text = string.format("★ Implement all required (%d)", #required),
    			special = "required",
    			covers = required,
    		})
    	end
    	table.insert(items, {
    		text = string.format("★ Override all inherited (%d)", #methods),
    		special = "all",
    		covers = methods,
    	})
    	for _, g in ipairs(groups) do
    		local extra = g.required > 0 and string.format(", %d required", g.required) or ""
    		table.insert(items, {
    			text = string.format("── %s (%d method%s%s) ──", g.name, #g.methods, #g.methods == 1 and "" or "s", extra),
    			covers = g.methods,
    		})
    		for _, m in ipairs(g.methods) do
    			table.insert(items, { text = label(m) .. "   " .. g.name, method = m })
    		end
    	end

    	-- Stubs fetched for the preview, keyed by method.
    	local cache = {}

    	local function show(pctx, text)
    		pctx.preview:reset()
    		pctx.preview:set_lines(vim.split(text, "\n"))
    		pctx.preview:highlight({ ft = "java" })
    	end

    	local function preview(pctx)
    		local item = pctx.item
    		if not item then
    			return
    		end
    		if not item.method then
    			-- Group / shortcut rows: list what choosing them adds.
    			local lines = { "// Applies to " .. #item.covers .. " method(s):", "" }
    			for _, m in ipairs(item.covers) do
    				table.insert(lines, string.format("%s(%s)%s", m.name, params_of(m), m.unimplemented and "  // required" or ""))
    			end
    			show(pctx, table.concat(lines, "\n"))
    			return
    		end

    		local key = key_of(item.method)
    		if cache[key] then
    			show(pctx, cache[key])
    			return
    		end
    		show(pctx, "// generating preview…")
    		local params = { context = ctx.params, overridableMethods = { item.method } }
    		client:request("java/addOverridableMethods", params, function(err, edit)
    			cache[key] = err and ("// preview failed: " .. err.message) or stub_text(edit or {})
    			if pctx.picker.closed then
    				return
    			end
    			-- Only paint if the cursor is still on this row.
    			local cur = pctx.picker:current()
    			if cur and cur.text == item.text then
    				show(pctx, cache[key])
    			end
    		end, ctx.bufnr)
    	end

    	--- Method rows currently visible (after the search filter), no group/★ rows.
    	local function visible_methods(picker)
    		return vim.tbl_filter(function(it)
    			return it.method ~= nil
    		end, picker.list.items)
    	end

    	Snacks.picker.pick({
    		title = "Override / Implement Methods",
    		items = items,
    		format = "text",
    		preview = preview,
    		layout = {
    			preset = "select",
    			-- The select preset hides the preview and is small; show it and give it room.
    			hidden = { "none" },
    			layout = { width = 0.7, max_width = 140, height = 0.7, min_height = 12 },
    		},
    		actions = {
    			mark_all_methods = function(picker)
    				local visible = visible_methods(picker)
    				local all_marked = #visible > 0
    				for _, it in ipairs(visible) do
    					if not picker.list.selected_map[picker.list:select_key(it)] then
    						all_marked = false
    						break
    					end
    				end
    				picker.list:set_selected(all_marked and {} or visible)
    			end,
    			mark_required = function(picker)
    				picker.list:set_selected(vim.tbl_filter(function(it)
    					return it.method and it.method.unimplemented
    				end, picker.list.items))
    			end,
    			clear_marks = function(picker)
    				picker.list:set_selected({})
    			end,
    		},
    		win = {
    			input = {
    				keys = {
    					["<c-e>"] = { "mark_all_methods", mode = { "n", "i" } },
    					["<c-y>"] = { "mark_required", mode = { "n", "i" } },
    					["<c-x>"] = { "clear_marks", mode = { "n", "i" } },
    				},
    			},
    			list = {
    				keys = {
    					["<c-e>"] = "mark_all_methods",
    					["<c-y>"] = "mark_required",
    					["<c-x>"] = "clear_marks",
    					["a"] = "mark_all_methods",
    					["r"] = "mark_required",
    					["x"] = "clear_marks",
    				},
    			},
    		},
    		confirm = function(picker, item)
    			local chosen = picker:selected({ fallback = true })
    			picker:close()
    			if not item and #chosen == 0 then
    				return
    			end

    			-- Group and ★ rows expand to everything they cover; duplicates are dropped.
    			local out, seen = {}, {}
    			local function add(m)
    				local key = key_of(m)
    				if not seen[key] then
    					seen[key] = true
    					table.insert(out, m)
    				end
    			end
    			for _, it in ipairs(chosen) do
    				if it.method then
    					add(it.method)
    				elseif it.covers then
    					vim.tbl_map(add, it.covers)
    				end
    			end
    			vim.schedule(function()
    				apply(client, ctx, out)
    			end)
    		end,
    	})
    end

    --- Handler for the `java.action.overrideMethodsPrompt` client command.
    function M.prompt(_, ctx)
    	local client = vim.lsp.get_client_by_id(ctx.client_id)
    	if not client then
    		return
    	end
    	client:request("java/listOverridableMethods", ctx.params, function(err, result)
    		if err then
    			vim.notify("Error getting overridable methods: " .. err.message, vim.log.levels.WARN)
    			return
    		end
    		if not result or not result.methods or #result.methods == 0 then
    			vim.notify("No methods to override", vim.log.levels.INFO)
    			return
    		end
    		pick(client, ctx, result.methods)
    	end, ctx.bufnr)
    end

    return M
  '';
  # nvim-jdtls client: per-project root/workspace, per-project Gradle JDK.
  jdtlsSetup = ''
    local opts = vim.json.decode([==[${builtins.toJSON javaOpts}]==])
    	local home = os.getenv("HOME")

    	local bundles = {}
    	for _, g in ipairs(opts.bundle_globs) do
    		vim.list_extend(bundles, vim.fn.glob(g, false, true))
    	end
    	local function sdk_jdk(major)
    		return opts.jdks[major]
    	end
    	local runtimes = opts.runtimes
    	local lombok = opts.lombok or ""

    	local root_markers = {
    		"settings.gradle",
    		"settings.gradle.kts",
    		"build.gradle",
    		"build.gradle.kts",
    		"pom.xml",
    		"mvnw",
    		".git",
    	}

    	local settings = {
    		java = {
    			signatureHelp = { enabled = true },
    			-- jdtls' equivalent of clangd's --function-arg-placeholders:
    			-- without it, method completions never carry argument snippets.
    			completion = {
    				guessMethodArguments = true,
    				-- static-import suggestions, e.g. Objects.requireNonNull
    				favoriteStaticMembers = {
    					"java.util.Objects.requireNonNull",
    					"java.util.Objects.requireNonNullElse",
    					"org.junit.jupiter.api.Assertions.*",
    				},
    				importOrder = { "java", "javax", "org", "com", "" },
    			},
    			-- fetch library sources/Javadoc so gd and K show real code
    			eclipse = { downloadSources = true },
    			maven = { downloadSources = true },
    			sources = {
    				organizeImports = {
    					-- never collapse to wildcard imports
    					starThreshold = 99,
    					staticStarThreshold = 99,
    				},
    			},
    			codeGeneration = { useBlocks = true },
    			inlayHints = {
    				parameterNames = { enabled = "all" },
    			},
    			format = {
    				settings = {
    					url = opts.formatter_url,
    					profile = "80col",
    				},
    			},
    			import = {
    				gradle = {
    					enabled = true,
    					wrapper = { enabled = true },
    				},
    			},
    			imports = {
    				gradle = {
    					wrapper = {
    						checksums = {
    							{
    								sha256 = "3b8a25775a69158b5ad2b1d17a80a88dc7b40a352a73eb27d06c612a7ce68e98",
    								allowed = true,
    							},
    						},
    					},
    				},
    			},
    			configuration = {
    				runtimes = runtimes,
    			},
    		},
    	}

    	local function on_attach(_, bufnr)
    		local jdtls = require("jdtls")
    		local set = function(mode, keys, cmd, desc)
    			vim.keymap.set(mode, keys, cmd, { buffer = bufnr, desc = desc })
    		end
    		set("n", "K", vim.lsp.buf.hover, "Show documentation")
    		set("n", "gd", vim.lsp.buf.definition, "Go to definition")
    		set("n", "<leader>ca", vim.lsp.buf.code_action, "See available code actions")
    		set("n", "<leader>rn", vim.lsp.buf.rename, "Smart rename")
    		set("i", "<C-k>", vim.lsp.buf.signature_help, "Show signature help")
    		set("n", "<leader>oi", jdtls.organize_imports, "Organize imports")
    		set("n", "<leader>tc", jdtls.test_class, "Test class")
    		set("n", "<leader>tm", jdtls.test_nearest_method, "Test nearest method")
    		-- Refactorings (visual-mode ones act on the selection)
    		set("n", "<leader>ev", jdtls.extract_variable, "Extract variable")
    		set("x", "<leader>ev", function()
    			jdtls.extract_variable(true)
    		end, "Extract variable")
    		set("n", "<leader>ec", jdtls.extract_constant, "Extract constant")
    		set("x", "<leader>ec", function()
    			jdtls.extract_constant(true)
    		end, "Extract constant")
    		set("x", "<leader>em", function()
    			jdtls.extract_method(true)
    		end, "Extract method")
    		vim.lsp.inlay_hint.enable(true, { bufnr = bufnr })

    		jdtls.setup_dap({ hotcodereplace = "auto" })
    		require("jdtls.dap").setup_dap_main_class_configs()
    	end

    	-- Built per buffer so each Java file attaches to its own project root
    	-- and gets its own jdtls workspace.
    	local function make_config(bufnr)
    		local root_dir = vim.fs.root(bufnr, root_markers)
    			or vim.fs.dirname(vim.api.nvim_buf_get_name(bufnr))
    		-- Key the workspace on the full root path so same-named folders in
    		-- different places never share a jdtls workspace.
    		local workspace_dir = home .. "/.cache/jdtls-workspace/" .. root_dir:gsub("[/\\:]", "_")

    		-- Pick the JVM Gradle itself runs on, per project. Gradle 9+ can run on
    		-- JDK 25 (needed by e.g. Fabric Loom builds that require Java 25);
    		-- older wrappers (8.x) can't, so they stay on the default JDK 21.
    		local project_settings = vim.deepcopy(settings)
    		local props = root_dir .. "/gradle/wrapper/gradle-wrapper.properties"
    		if vim.fn.filereadable(props) == 1 then
    			local text = table.concat(vim.fn.readfile(props), "\n")
    			local major = tonumber(text:match("gradle%-(%d+)[%.%d]*%-"))
    			local jdk = major and major >= 9 and sdk_jdk("25") or sdk_jdk("21")
    			if jdk then
    				project_settings.java.import.gradle.java = { home = jdk }
    			end
    		end

    		local cmd = {
    			opts.jdtls,
    			"-data",
    			workspace_dir,
    			"--jvm-arg=-Xmx4G",
    			"--jvm-arg=-XX:+UseG1GC",
    		}
    		if lombok ~= "" then
    			table.insert(cmd, "--jvm-arg=-javaagent:" .. lombok)
    		end

    		return {
    			cmd = cmd,
    			root_dir = root_dir,
    			-- jdtls.start_or_attach() bypasses vim.lsp.config("*", ...), so it
    			-- never inherits blink's capabilities merge -- set them explicitly
    			-- or jdtls never learns the client can expand snippet completions.
    			capabilities = require("blink.cmp").get_lsp_capabilities(),
    			settings = project_settings,
    			init_options = {
    				bundles = bundles,
    				-- Needed for generate-constructor/toString/etc. and import
    				-- code actions to work properly.
    				extendedClientCapabilities = require("jdtls").extendedClientCapabilities,
    				-- Gradle import runs during initialize, before didChangeConfiguration
    				-- delivers `settings`; pass them at init too so the wrapper checksum
    				-- allowlist is already known when the import starts.
    				settings = project_settings,
    			},
    			on_attach = on_attach,
    			-- Scrollable picker with "implement all required" / "override all
    			-- inherited" shortcuts instead of the numbered text prompt.
    			commands = {
    				["java.action.overrideMethodsPrompt"] = require("java_override").prompt,
    			},
    		}
    	end

    	local function attach(bufnr)
    		if vim.bo[bufnr].buftype ~= "" then
    			return
    		end
    		require("jdtls").start_or_attach(make_config(bufnr))
    	end

    	if vim.bo.filetype == "java" then
    		attach(vim.api.nvim_get_current_buf())
    	end
    	vim.api.nvim_create_autocmd("FileType", {
    		group = vim.api.nvim_create_augroup("UserJdtls", { clear = true }),
    		pattern = "java",
    		callback = function(args)
    			attach(args.buf)
    		end,
    	})
  '';
  gradleCommand = ''
    -- :Gradle — pick a task from `gradle tasks --all` in Telescope and run it in a terminal split.
    vim.api.nvim_create_user_command("Gradle", function()
    	local root = vim.fs.root(
    		0,
    		{ "gradlew", "settings.gradle", "settings.gradle.kts", "build.gradle", "build.gradle.kts" }
    	)
    	if not root then
    		return vim.notify("No Gradle project found", vim.log.levels.ERROR)
    	end
    	local gradle = vim.uv.fs_stat(root .. "/gradlew") and "./gradlew" or "gradle"
    	vim.notify("Loading Gradle tasks...")
    	vim.system({ gradle, "-q", "tasks", "--all" }, { text = true, cwd = root }, function(res)
    		vim.schedule(function()
    			if res.code ~= 0 then
    				return vim.notify(res.stderr, vim.log.levels.ERROR)
    			end
    			-- `tasks --all` output: "Group tasks" / "-----" header, then "name - description" lines.
    			local tasks, group, prev = {}, "Other", nil
    			for line in res.stdout:gmatch("[^\n]+") do
    				if line:match("^%-+$") and prev and prev:match(" tasks$") then
    					group = prev:gsub(" tasks$", "")
    				else
    					local name, desc = line:match("^([%w:_%-%.]+) %- (.*)")
    					name = name or line:match("^([%w:_%-%.]+)$")
    					if name then
    						table.insert(tasks, { group = group, name = name, desc = desc or "" })
    					end
    				end
    				prev = line
    			end
    			local items = {}
    			for _, t in ipairs(tasks) do
    				items[#items + 1] = { text = t.group .. " " .. t.name .. " " .. t.desc, task = t }
    			end
    			Snacks.picker.pick({
    				title = "Gradle tasks",
    				items = items,
    				format = function(item)
    					local t = item.task
    					return { { t.group .. " ", "Comment" }, { t.name .. " ", "Function" }, { t.desc } }
    				end,
    				confirm = function(picker, item)
    					picker:close()
    					if item then
    						vim.cmd("botright split | lcd " .. vim.fn.fnameescape(root))
    						vim.cmd.terminal(gradle .. " " .. item.task.name)
    					end
    				end,
    			})
    		end)
    	end)
    end, {})
  '';
  javaSnippets = pkgs.writeTextDir "java.lua" ''
    local ls = require("luasnip")
    local s = ls.snippet
    local i = ls.insert_node
    local f = ls.function_node
    local rep = require("luasnip.extras").rep
    local fmt = require("luasnip.extras.fmt").fmt

    return {
    	s(
    		"newfile",
    		fmt(
    			[[
    package {};

    public class {} {{
        {}
    }}
    ]],
    			{
    				f(function()
    					local dir = vim.fn.expand("%:p:h")
    					local rel = dir:match("[/\\]java[/\\](.+)$") or vim.fn.fnamemodify(dir, ":t")
    					return (rel:gsub("[/\\]", "."))
    				end),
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
    public {} with{}({} {}) {{
        this.{} = {};
        return this;
    }}
    ]],
    			{ i(1, "Builder"), i(2, "Prop"), i(3, "Type"), i(4, "value"), i(5, "field"), rep(4) }
    		)
    	),
    }
  '';
  jdks = {
    "17" = pkgs.jdk17;
    "21" = pkgs.jdk21;
  }
  // lib.optionalAttrs (pkgs ? jdk25) { "25" = pkgs.jdk25; };
  javaOpts = {
    jdtls = "${pkgs.jdt-language-server}/bin/jdtls";
    lombok = "${pkgs.lombok}/share/java/lombok.jar";
    formatter_url = "${./eclipse-formatter.xml}";
    bundle_globs = [
      "${ext.vscode-java-debug}/share/vscode/extensions/vscjava.vscode-java-debug/server/com.microsoft.java.debug.plugin-*.jar"
      "${ext.vscode-java-test}/share/vscode/extensions/vscjava.vscode-java-test/server/*.jar"
    ];
    jdks = lib.mapAttrs (_: p: toString p.home) jdks;
    runtimes = lib.mapAttrsToList (v: p: {
      name = "JavaSE-${v}";
      path = toString p.home;
      default = v == "21";
    }) jdks;
  };
in
{
  options.myConfig.apps.editors.neovim.languages.java.enable =
    lib.mkEnableOption "Java support in Neovim";

  config = lib.mkIf (config.myConfig.apps.editors.neovim.enable && cfg.enable) {
    programs.nvf.settings.vim = {
      languages.java = {
        enable = true;
        lsp.enable = false; # nvim-jdtls owns the client
        extensions.gradle-nvim.enable = true;
      };

      extraPlugins.nvim-jdtls.package = pkgs.vimPlugins.nvim-jdtls;
      luaConfigRC.java = inputs.nvf.lib.nvim.dag.entryAnywhere (
        lib.concatStringsSep "\n" [
          (preload "java_override" javaOverride)
          "(function()\n${jdtlsSetup}\nend)()"
          gradleCommand
          "require('luasnip.loaders.from_lua').lazy_load({ paths = '${javaSnippets}' })"
        ]
      );

      extraPackages = [
        pkgs.gradle
        pkgs.checkstyle
      ];

      formatter.conform-nvim.setupOpts = {
        formatters_by_ft.java = [
          "organize_java_imports"
          "lsp_format"
        ];
        # Groups imports by top-level package; runs before the LSP formatter.
        formatters.organize_java_imports.format = mkLuaInline ''
          function(_, _, lines, callback)
          					for _, l in ipairs(lines) do
          						if l:match("^%s*//.*noformat") then
          							callback(nil, lines)
          							return
          						end
          					end

          					local first, last
          					local statics, groups, order = {}, {}, {}
          					for idx, l in ipairs(lines) do
          						local imp = l:match("^%s*(import%s+.-);?%s*$")
          						if imp then
          							first = first or idx
          							last = idx
          							imp = imp:gsub("%s*$", "") .. ";"
          							if imp:match("^import%s+static") then
          								table.insert(statics, imp)
          							else
          								local pkg = imp:match("^import%s+([%w_]+)%.") or ""
          								if not groups[pkg] then
          									groups[pkg] = {}
          									table.insert(order, pkg)
          								end
          								table.insert(groups[pkg], imp)
          							end
          						end
          					end

          					if not first then
          						callback(nil, lines)
          						return
          					end

          					table.sort(statics)
          					for _, g in pairs(groups) do
          						table.sort(g)
          					end
          					local rank = { java = 0, javax = 1 }
          					table.sort(order, function(a, b)
          						local ra, rb = rank[a] or 2, rank[b] or 2
          						if ra ~= rb then
          							return ra < rb
          						end
          						return a < b
          					end)

          					local out = {}
          					if #statics > 0 then
          						vim.list_extend(out, statics)
          						table.insert(out, "")
          					end
          					for i, pkg in ipairs(order) do
          						vim.list_extend(out, groups[pkg])
          						if i < #order then
          							table.insert(out, "")
          						end
          					end

          					local new_lines = {}
          					for i = 1, first - 1 do
          						table.insert(new_lines, lines[i])
          					end
          					vim.list_extend(new_lines, out)
          					for i = last + 1, #lines do
          						table.insert(new_lines, lines[i])
          					end

          					callback(nil, new_lines)
          				end
        '';
      };

      diagnostics.nvim-lint.linters_by_ft.java = [ "checkstyle" ];
    };
  };
}
