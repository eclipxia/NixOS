-- Small plugin setups ported 1:1 from the old lazy.nvim specs.
local M = {}

function M.diagnostics()
    require("tiny-inline-diagnostic").setup({
      options = {
        multilines = { enabled = true },
        severity = { vim.diagnostic.severity.ERROR, vim.diagnostic.severity.WARN },
      },
    })

    -- strchars() throws E976 on a line containing a NUL byte (binary files),
    -- which aborts every render. Treat that line as having no inlay hints.
    local extmarks = require("tiny-inline-diagnostic.extmarks")
    local count = extmarks.count_inlay_hints_characters
    extmarks.count_inlay_hints_characters = function(...)
      local ok, n = pcall(count, ...)
      return ok and n or 0
    end
end

function M.mdkite()
		require("mdkite").setup({
			instance_mode = "takeover", -- "takeover" or "multi" (see below)
			port = 0, -- 0 = auto (8421 for takeover, OS-assigned for multi)
			open_browser = true, -- auto-open browser on start

			content_name = "content.md", -- workspace content file
			index_name = "index.html", -- workspace HTML file
			workspace_dir = nil, -- nil = auto (shared for takeover, per-buffer for multi)

			overwrite_index_on_start = true, -- copy plugin's index.html on every start

			auto_refresh = true, -- auto-update on buffer changes
			auto_refresh_events = { -- which events trigger refresh
				"InsertLeave",
				"TextChanged",
				"TextChangedI",
				"BufWritePost",
			},
			debounce_ms = 300, -- debounce interval
			notify_on_refresh = false, -- show notification on refresh

			mermaid_renderer = "js", -- "js" (browser mermaid.js) or "rust" (mmdr CLI, ~400x faster)

			scroll_sync = true, -- browser follows cursor position
		})
end

function M.table_nvim()
        -- 1. Setup the plugin
        require('table-nvim').setup({})

        local table_augroup = vim.api.nvim_create_augroup("TableNvimAutoRealign", { clear = true })

        vim.api.nvim_create_autocmd("BufWritePre", {
            group = table_augroup,
            pattern = "*.md",             desc = "Auto-realign Markdown tables before saving",
            callback = function()
                if vim.fn.exists(":TableRealign") == 1 then
                    vim.cmd("TableRealign")
                end
            end,
        })
end

return M
