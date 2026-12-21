-- Route pylint through the active venv (ported from plugins/lsp/lint.lua).
local M = {}

function M.setup()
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

end

return M
