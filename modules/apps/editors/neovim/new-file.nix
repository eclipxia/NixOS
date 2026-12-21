# One keymap pair (<leader>nf / <leader>nd) for Java and C#: new package or
# folder, new class/interface/enum/record. The Lua modules are registered in
# package.preload so `require("java_new")` etc. resolve without a runtime dir.
{
  config,
  inputs,
  lib,
  ...
}:
let
  cfg = config.myConfig.apps.editors.neovim;
  inherit (config.myConfig.apps.editors.neovim) languages;
  preload = name: code: ''
    package.preload["${name}"] = function(...)
    ${code}
    end
  '';

  javaNew = ''
    -- Create Java packages and types (class/interface/enum/record) with a
    -- package declaration and a starter body, IntelliJ "New > Java Class" style.
    --
    -- Target directory, in order: the directory under the cursor in nvim-tree,
    -- else the directory of the current buffer, else the working directory.
    -- The package is derived from the path after src/<set>/java.
    local M = {}

    local function trim_slash(p)
    	return (p:gsub("/+$", ""))
    end

    -- Directory the new thing should be created in.
    local function target_dir()
    	if vim.bo.filetype == "NvimTree" then
    		local ok, api = pcall(require, "nvim-tree.api")
    		local node = ok and api.tree.get_node_under_cursor() or nil
    		if node and node.absolute_path then
    			return trim_slash(node.type == "directory" and node.absolute_path or vim.fs.dirname(node.absolute_path))
    		end
    	end
    	local name = vim.api.nvim_buf_get_name(0)
    	if name ~= "" then
    		return trim_slash(vim.fs.dirname(name))
    	end
    	return trim_slash(vim.fn.getcwd())
    end

    -- Source root (.../src/<set>/java) containing dir, or the project's
    -- src/main/java when dir is outside one (e.g. the project root).
    local function source_root(dir)
    	local root = (dir .. "/"):match("^(.*/src/[^/]+/java)/")
    	if root then
    		return root
    	end
    	local default = dir .. "/src/main/java"
    	if vim.fn.isdirectory(default) == 1 then
    		return default
    	end
    	local project = vim.fs.root(dir, { "settings.gradle", "settings.gradle.kts", "build.gradle", "build.gradle.kts", "pom.xml", ".git" })
    	if project and vim.fn.isdirectory(project .. "/src/main/java") == 1 then
    		return project .. "/src/main/java"
    	end
    end

    -- Directory path inside the source root, e.g. "com/foo" -> "com.foo".
    local function package_of(dir, root)
    	if dir == root then
    		return ""
    	end
    	if dir:sub(1, #root + 1) ~= root .. "/" then
    		return nil
    	end
    	return (dir:sub(#root + 2):gsub("/", "."))
    end

    local function join_pkg(a, b)
    	if a == "" then
    		return b
    	end
    	if b == "" then
    		return a
    	end
    	return a .. "." .. b
    end

    local function valid_ident(s)
    	return s:match("^[%a_$][%w_$]*$") ~= nil
    end

    -- Resolve where a (possibly dotted) name goes relative to the target dir.
    -- Returns root, package, simple-name-or-nil.
    local function resolve(dir, input, wants_type)
    	local root = source_root(dir)
    	if not root then
    		vim.notify("JavaNew: no src/<set>/java source root found from " .. dir, vim.log.levels.ERROR)
    		return
    	end
    	local base = package_of(dir, root)
    	if not base then
    		vim.notify("JavaNew: " .. dir .. " is not inside " .. root, vim.log.levels.ERROR)
    		return
    	end

    	local parts = vim.split(input, ".", { plain = true })
    	for _, part in ipairs(parts) do
    		if not valid_ident(part) then
    			vim.notify("JavaNew: '" .. part .. "' is not a valid Java identifier", vim.log.levels.ERROR)
    			return
    		end
    	end

    	local name
    	if wants_type then
    		name = table.remove(parts)
    	end
    	return root, join_pkg(base, table.concat(parts, ".")), name
    end

    local function body(kind, name)
    	if kind == "record" then
    		return ("public record %s() {}\n"):format(name)
    	end
    	if kind == "exception" then
    		-- Checked exception with the four standard constructors.
    		return table.concat({
    			("public class %s extends Exception {"):format(name),
    			("    public %s() {"):format(name),
    			"        super();",
    			"    }",
    			"",
    			("    public %s(String message) {"):format(name),
    			"        super(message);",
    			"    }",
    			"",
    			("    public %s(String message, Throwable cause) {"):format(name),
    			"        super(message, cause);",
    			"    }",
    			"",
    			("    public %s(Throwable cause) {"):format(name),
    			"        super(cause);",
    			"    }",
    			"}",
    			"",
    		}, "\n")
    	end
    	return ("public %s %s {\n    \n}\n"):format(kind, name)
    end

    --- New package: prompts for a dotted name relative to the target dir.
    function M.new_package()
    	local dir = target_dir()
    	vim.ui.input({ prompt = "New package (e.g. util.io): " }, function(input)
    		if not input or input == "" then
    			return
    		end
    		local root, pkg = resolve(dir, input, false)
    		if not root then
    			return
    		end
    		vim.fn.mkdir(root .. "/" .. pkg:gsub("%.", "/"), "p")
    		vim.notify("Created package " .. pkg)
    	end)
    end

    --- New type: prompts for a name (optionally prefixed by sub-packages) and kind.
    function M.new_type(kind)
    	local dir = target_dir()

    	local function create(chosen)
    		vim.ui.input({ prompt = "New " .. chosen .. " (Name or sub.pkg.Name): " }, function(input)
    			if not input or input == "" then
    				return
    			end
    			local root, pkg, name = resolve(dir, input, true)
    			if not root then
    				return
    			end

    			local out_dir = root .. (pkg ~= "" and "/" .. pkg:gsub("%.", "/") or "")
    			local path = out_dir .. "/" .. name .. ".java"
    			if vim.uv.fs_stat(path) then
    				vim.notify("JavaNew: " .. path .. " already exists", vim.log.levels.ERROR)
    				return
    			end
    			vim.fn.mkdir(out_dir, "p")

    			local lines = {}
    			if pkg ~= "" then
    				vim.list_extend(lines, { "package " .. pkg .. ";", "" })
    			end
    			vim.list_extend(lines, vim.split(body(chosen, name), "\n", { plain = true, trimempty = true }))
    			vim.fn.writefile(lines, path)

    			vim.cmd.edit(vim.fn.fnameescape(path))
    			-- Land inside the body: the blank line in a class, the parens in a record.
    			if chosen == "exception" then
    				-- Already complete; just stay in normal mode on the class line.
    				vim.cmd("normal! gg")
    				vim.fn.search("^public class")
    				return
    			elseif chosen == "record" then
    				vim.cmd("normal! $F)")
    			else
    				vim.cmd("normal! G")
    				vim.cmd("normal! k$")
    			end
    			vim.cmd.startinsert({ bang = chosen ~= "record" })
    		end)
    	end

    	if kind then
    		return create(kind)
    	end
    	vim.ui.select({ "class", "interface", "enum", "record", "exception" }, { prompt = "Java type:" }, function(choice)
    		if choice then
    			create(choice)
    		end
    	end)
    end

    M.target_dir = target_dir

    return M
  '';
  csNew = ''
    -- Create C# folders (namespaces) and types (class/interface/enum/record/
    -- struct/exception) with a file-scoped namespace and a starter body.
    --
    -- Target directory, in order: the directory under the cursor in nvim-tree,
    -- else the directory of the current buffer, else the working directory.
    -- The namespace is <RootNamespace of the nearest .csproj> + the folder path
    -- below that project, which is what `dotnet new` / Visual Studio would do.
    local M = {}

    local function trim_slash(p)
    	return (p:gsub("/+$", ""))
    end

    local function target_dir()
    	if vim.bo.filetype == "NvimTree" then
    		local ok, api = pcall(require, "nvim-tree.api")
    		local node = ok and api.tree.get_node_under_cursor() or nil
    		if node and node.absolute_path then
    			return trim_slash(node.type == "directory" and node.absolute_path or vim.fs.dirname(node.absolute_path))
    		end
    	end
    	local name = vim.api.nvim_buf_get_name(0)
    	if name ~= "" then
    		return trim_slash(vim.fs.dirname(name))
    	end
    	return trim_slash(vim.fn.getcwd())
    end

    -- Nearest .csproj at or above dir.
    local function find_csproj(dir)
    	return vim.fs.find(function(name)
    		return name:match("%.csproj$") ~= nil
    	end, { path = dir, upward = true, type = "file", limit = 1 })[1]
    end

    local function ident_segment(s)
    	-- Folder names that aren't valid identifiers become underscores, like VS.
    	return (s:gsub("[^%w_]", "_"):gsub("^(%d)", "_%1"))
    end

    -- Returns project dir, root namespace, whether ImplicitUsings is on.
    local function project_info(csproj)
    	local text = table.concat(vim.fn.readfile(csproj), "\n")
    	local root_ns = text:match("<RootNamespace>%s*([^<%s]+)%s*</RootNamespace>")
    		or ident_segment(vim.fn.fnamemodify(csproj, ":t:r"))
    	local implicit = text:match("<ImplicitUsings>%s*(%a+)%s*</ImplicitUsings>")
    	return vim.fs.dirname(csproj), root_ns, implicit ~= nil and implicit:lower() ~= "disable"
    end

    local function valid_ident(s)
    	return s:match("^[%a_][%w_]*$") ~= nil
    end

    local function namespace_of(dir, project_dir, root_ns)
    	if dir == project_dir then
    		return root_ns
    	end
    	if dir:sub(1, #project_dir + 1) ~= project_dir .. "/" then
    		return nil
    	end
    	local parts = { root_ns }
    	for seg in dir:sub(#project_dir + 2):gmatch("[^/]+") do
    		parts[#parts + 1] = ident_segment(seg)
    	end
    	return table.concat(parts, ".")
    end

    -- Resolve a (possibly dotted) input relative to the target dir.
    -- Returns out_dir, namespace, name-or-nil, implicit_usings.
    local function resolve(dir, input, wants_type)
    	local csproj = find_csproj(dir)
    	if not csproj then
    		vim.notify("CsNew: no .csproj found at or above " .. dir, vim.log.levels.ERROR)
    		return
    	end
    	local project_dir, root_ns, implicit = project_info(csproj)
    	local ns = namespace_of(dir, project_dir, root_ns)
    	if not ns then
    		vim.notify("CsNew: " .. dir .. " is outside " .. project_dir, vim.log.levels.ERROR)
    		return
    	end

    	local parts = vim.split(input, ".", { plain = true })
    	for _, part in ipairs(parts) do
    		if not valid_ident(part) then
    			vim.notify("CsNew: '" .. part .. "' is not a valid C# identifier", vim.log.levels.ERROR)
    			return
    		end
    	end
    	local name
    	if wants_type then
    		name = table.remove(parts)
    	end

    	local out_dir = dir
    	if #parts > 0 then
    		out_dir = dir .. "/" .. table.concat(parts, "/")
    		ns = ns .. "." .. table.concat(parts, ".")
    	end
    	return out_dir, ns, name, implicit
    end

    -- Braces on the same line, matching the K&R preference in your editorconfig.
    local function body(kind, name)
    	if kind == "record" then
    		return ("public record %s();\n"):format(name)
    	elseif kind == "exception" then
    		return table.concat({
    			("public class %s : Exception {"):format(name),
    			("    public %s() {"):format(name),
    			"    }",
    			"",
    			("    public %s(string message) : base(message) {"):format(name),
    			"    }",
    			"",
    			("    public %s(string message, Exception innerException) : base(message, innerException) {"):format(
    				name
    			),
    			"    }",
    			"}",
    			"",
    		}, "\n")
    	end
    	return ("public %s %s {\n    \n}\n"):format(kind, name)
    end

    --- New folder (== new namespace): prompts for a dotted name relative to the target dir.
    function M.new_folder()
    	local dir = target_dir()
    	vim.ui.input({ prompt = "New folder/namespace (e.g. Services.Http): " }, function(input)
    		if not input or input == "" then
    			return
    		end
    		local out_dir, ns = resolve(dir, input, false)
    		if not out_dir then
    			return
    		end
    		vim.fn.mkdir(out_dir, "p")
    		vim.notify("Created folder for namespace " .. ns)
    	end)
    end

    --- New type: prompts for a name (optionally prefixed by sub-folders) and kind.
    function M.new_type(kind)
    	local dir = target_dir()

    	local function create(chosen)
    		vim.ui.input({ prompt = "New " .. chosen .. " (Name or Sub.Name): " }, function(input)
    			if not input or input == "" then
    				return
    			end
    			local out_dir, ns, name, implicit = resolve(dir, input, true)
    			if not out_dir then
    				return
    			end

    			local path = out_dir .. "/" .. name .. ".cs"
    			if vim.uv.fs_stat(path) then
    				vim.notify("CsNew: " .. path .. " already exists", vim.log.levels.ERROR)
    				return
    			end
    			vim.fn.mkdir(out_dir, "p")

    			local lines = {}
    			-- Exceptions need System; with ImplicitUsings it's already global.
    			if chosen == "exception" and not implicit then
    				vim.list_extend(lines, { "using System;", "" })
    			end
    			vim.list_extend(lines, { "namespace " .. ns .. ";", "" })
    			vim.list_extend(lines, vim.split(body(chosen, name), "\n", { plain = true, trimempty = true }))
    			vim.fn.writefile(lines, path)

    			vim.cmd.edit(vim.fn.fnameescape(path))
    			if chosen == "exception" then
    				-- Already complete; stay in normal mode on the type line.
    				vim.cmd("normal! gg")
    				vim.fn.search("^public class")
    				return
    			elseif chosen == "record" then
    				vim.cmd("normal! G$")
    			else
    				vim.cmd("normal! G")
    				vim.cmd("normal! k$")
    			end
    			vim.cmd.startinsert({ bang = chosen ~= "record" })
    		end)
    	end

    	if kind then
    		return create(kind)
    	end
    	vim.ui.select({ "class", "interface", "enum", "record", "struct", "exception" }, { prompt = "C# type:" }, function(choice)
    		if choice then
    			create(choice)
    		end
    	end)
    end

    M.target_dir = target_dir

    return M
  '';
  newFile = ''
    -- One keymap pair for Java and C#: picks the language from the current
    -- buffer, then from the project around the target directory, and forwards to java_new / cs_new.
    local M = {}

    local function has_csproj(dir)
    	return #vim.fs.find(function(name)
    		return name:match("%.csproj$") ~= nil
    	end, { path = dir, upward = true, type = "file", limit = 1 }) > 0
    end

    local function has_jvm_build(dir)
    	return vim.fs.root(dir, {
    		"settings.gradle",
    		"settings.gradle.kts",
    		"build.gradle",
    		"build.gradle.kts",
    		"pom.xml",
    	}) ~= nil
    end

    local function detect()
    	local ft = vim.bo.filetype
    	if ft == "java" or ft == "cs" then
    		return ft
    	end
    	-- nvim-tree / other buffers: look at the project around the target dir.
    	local dir = require("java_new").target_dir()
    	local cs, java = has_csproj(dir), has_jvm_build(dir)
    	if cs and not java then
    		return "cs"
    	elseif java and not cs then
    		return "java"
    	elseif cs and java then
    		vim.notify("Both a .csproj and a Gradle/Maven build found; open a .java or .cs file first", vim.log.levels.WARN)
    		return nil
    	end
    	vim.notify("No Java (Gradle/Maven) or C# (.csproj) project found here", vim.log.levels.WARN)
    end

    function M.new_file()
    	local lang = detect()
    	if lang == "cs" then
    		require("cs_new").new_type()
    	elseif lang == "java" then
    		require("java_new").new_type()
    	end
    end

    function M.new_dir()
    	local lang = detect()
    	if lang == "cs" then
    		require("cs_new").new_folder()
    	elseif lang == "java" then
    		require("java_new").new_package()
    	end
    end

    return M
  '';
in
{
  config = lib.mkIf (cfg.enable && (languages.java.enable || languages.csharp.enable)) {
    programs.nvf.settings.vim.luaConfigRC.new-file = inputs.nvf.lib.nvim.dag.entryAnywhere (
      lib.concatStringsSep "\n" [
        (preload "java_new" javaNew)
        (preload "cs_new" csNew)
        (preload "new_file" newFile)
      ]
    );
  };
}
