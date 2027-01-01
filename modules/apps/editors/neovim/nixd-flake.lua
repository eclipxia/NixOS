-- on_init for nixd: evaluate the flake being edited, so completion knows its
-- options. Outside a flake, or in one you do not trust, nixd keeps its defaults.
-- Evaluating runs the flake's code, so it asks once per flake directory. Trusted
-- ones are listed in ~/.local/state/nvf/nixd-trusted-flakes (delete a line to
-- be asked again). "No" lasts until Neovim exits.
function(client)
  local root = client.root_dir
  if not root or not vim.uv.fs_stat(root .. "/flake.nix") then
    return
  end

  local list = vim.fn.stdpath("state") .. "/nixd-trusted-flakes"
  local trusted = vim.fn.filereadable(list) == 1 and vim.list_contains(vim.fn.readfile(list), root)
  if not trusted then
    _G.nixd_refused = _G.nixd_refused or {}
    if _G.nixd_refused[root] then
      return
    end
    local question = "Trust this flake? nixd will evaluate it for completion.\n" .. root
    if vim.fn.confirm(question, "&Yes\n&No", 2) ~= 1 then
      _G.nixd_refused[root] = true
      return
    end
    vim.fn.mkdir(vim.fn.stdpath("state"), "p")
    vim.fn.writefile({ root }, list, "a")
  end

  local function str(s)
    return '"' .. s:gsub('[\\"$]', "\\%0") .. '"'
  end
  local flake = "(builtins.getFlake " .. str(root) .. ")"
  local host = str((vim.uv.os_gethostname():gsub("%..*", "")))
  local kind = vim.uv.os_uname().sysname == "Darwin" and "darwinConfigurations" or "nixosConfigurations"

  -- This machine's configuration, else the first one the flake has.
  local options = ("let f = %s; all = (f.nixosConfigurations or { }) // (f.darwinConfigurations or { }); "
    .. "own = f.%s or { }; in (own.${%s} or (builtins.head (builtins.attrValues (if own != { } then own else all)))).options")
    :format(flake, kind, host)

  client.settings = vim.tbl_deep_extend("force", client.settings or {}, {
    nixd = {
      nixpkgs = { expr = "import (" .. flake .. ".inputs.nixpkgs or <nixpkgs>) { }" },
      options = { nixos = { expr = options } },
    },
  })
  client:notify("workspace/didChangeConfiguration", { settings = client.settings })
end
