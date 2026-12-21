-- Everything with no nvf option: kept as Lua. Called from core.nix.
local M = {}

function M.setup()
vim.g.neovide_hide_titlebar = true
vim.g.neovide_macos_simple_fullscreen = true
vim.g.neovide_position_animation_length = 0
vim.g.neovide_cursor_animation_length = 0.00
vim.g.neovide_cursor_trail_size = 0
vim.g.neovide_cursor_animate_in_insert_mode = false
vim.g.neovide_cursor_animate_command_line = false
vim.g.neovide_scroll_animation_far_lines = 0
vim.g.neovide_scroll_animation_length = 0.00
vim.g.neovide_scale_factor = 1.3
vim.api.nvim_set_hl(0, "Normal", { bg = "none" })
vim.api.nvim_set_hl(0, "NormalFloat", { bg = "none" })


-- Make "* talk to the real system clipboard (what Ctrl+V pastes) instead of
-- Wayland's primary selection. 'clipboard' stays unset, so plain y/d/p only
-- touch nvim's own registers.
-- Linux/Wayland only: macOS (pbcopy/pbpaste) already maps * and + to the
-- system clipboard, so nvim's built-in provider is used there.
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
	if vim.bo[buf].filetype == "sql" then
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

-- LSP attach keymaps (from plugins/lsp/lspconfig.lua)
local keymap = vim.keymap
			vim.api.nvim_create_autocmd("LspAttach", {
				group = vim.api.nvim_create_augroup("UserLspConfig", {}),
				callback = function(ev)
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
				end,
			})

			-- Inlay hints shift text as you type over them, so hide them in
			-- insert mode and restore on return to normal/visual.
			vim.api.nvim_create_autocmd("InsertEnter", {
				group = vim.api.nvim_create_augroup("UserInlayHintMode", {}),
				callback = function(ev)
					vim.lsp.inlay_hint.enable(false, { bufnr = ev.buf })
				end,
			})
			vim.api.nvim_create_autocmd("InsertLeave", {
				group = vim.api.nvim_create_augroup("UserInlayHintMode", { clear = false }),
				callback = function(ev)
					for _, client in ipairs(vim.lsp.get_clients({ bufnr = ev.buf })) do
						if client:supports_method("textDocument/inlayHint") then
							vim.lsp.inlay_hint.enable(true, { bufnr = ev.buf })
							break
						end
					end
				end,
			})
-- Huge files (e.g. an 83MB SQL dump) freeze nvim: sqls re-tokenizes the whole
-- buffer on every change, treesitter/syntax re-parse it. Skip them above 1MB.
local big_file = 1024 * 1024
local function is_big(buf)
	local stat = vim.uv.fs_stat(vim.api.nvim_buf_get_name(buf))
	return stat and stat.size > big_file
end

vim.api.nvim_create_autocmd("BufReadPre", {
	callback = function(ev)
		if is_big(ev.buf) then
			vim.b[ev.buf].bigfile = true
			vim.opt_local.syntax = "off"
			vim.opt_local.foldmethod = "manual"
			vim.opt_local.swapfile = false
			vim.opt_local.undolevels = -1
		end
	end,
})

vim.api.nvim_create_autocmd("LspAttach", {
	callback = function(ev)
		if vim.b[ev.buf].bigfile then
			vim.schedule(function()
				vim.lsp.buf_detach_client(ev.buf, ev.data.client_id)
			end)
		end
	end,
})

vim.api.nvim_create_autocmd("FileType", {
	callback = function(ev)
		if vim.b[ev.buf].bigfile then
			vim.treesitter.stop(ev.buf)
		end
	end,
})

-- Spell checking only where prose lives. Global `vim.opt.spell = true` cost
-- 36.8ms of startup (the fr spellfile alone is ~32ms of that).
vim.api.nvim_create_autocmd("FileType", {
	pattern = { "markdown", "text", "gitcommit", "tex", "rst" },
	callback = function()
		vim.opt_local.spell = true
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

-- sqls only parses MySQL/Postgres/SQLite style SQL. On T-SQL (GO batches,
-- DECLARE @vars, or a `-- tsql`/`-- mssql` marker) it spams parse errors and
-- can spin a core, so detach it there; Postgres etc. keep working.
local function looks_like_tsql(buf)
	for _, line in ipairs(vim.api.nvim_buf_get_lines(buf, 0, -1, false)) do
		local l = line:lower()
		if
			l:match("^%s*go%s*$")
			or l:match("^%s*declare%s+@")
			or l:match("^%s*%-%-%s*t?sql%s*$")
			or l:match("^%s*%-%-%s*mssql%s*$")
		then
			return true
		end
	end
	return false
end

vim.api.nvim_create_autocmd("LspAttach", {
	callback = function(ev)
		local client = vim.lsp.get_client_by_id(ev.data.client_id)
		if client and client.name == "sqls" and looks_like_tsql(ev.buf) then
			vim.schedule(function()
				vim.lsp.buf_detach_client(ev.buf, ev.data.client_id)
			end)
		end
	end,
})

-- Don't leave language servers (e.g. a stuck sqls) running after nvim exits.
vim.api.nvim_create_autocmd("VimLeavePre", {
	callback = function()
		for _, c in ipairs(vim.lsp.get_clients()) do c:stop(true) end
	end,
})
end

return M
