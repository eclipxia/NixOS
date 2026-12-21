# SQL / SQL Server. sqls for generic SQL; the T-SQL formatting helpers
# (sql_layout / sql_values / sql_signatures) are Lua modules registered in
# package.preload, and the T-SQL syntax additions ship as an after/syntax file.
{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.myConfig.apps.editors.neovim.languages.sql;
  inherit (lib.generators) mkLuaInline toLua;
  inherit (cfg) dialect;
  isTsql = dialect == "tsql";
  # sqls driver used when a buffer has no .sqls.json and no `-- pgsql` style
  # marker. T-SQL gets none: sqls' mssql driver is broken, SQL Server goes
  # through sqlserver-nvim instead.
  defaultDriver =
    {
      tsql = null;
      ansi = null;
      postgres = "postgresql";
      mysql = "mysql";
      sqlite = "sqlite3";
    }
    .${dialect};
  preload = name: code: ''
    package.preload["${name}"] = function(...)
    ${code}
    end
  '';

  sqlLayout = ''
    -- Project SQL layout, applied after sqlfluff (which collapses all alignment):
    --   1. CREATE/ALTER VIEW ... AS : the body is indented one level under AS
    --   2. SELECT list              : the `AS "alias"` of consecutive plain columns line up
    --   3. JOIN lines               : keyword, table, alias, ON columns and = line up
    -- Idempotent: each step normalises before it aligns. Used by conform
    -- (plugins/conform.lua, formatter "sql_layout").
    local INDENT = "    "

    local function width(s)
    	return vim.fn.strdisplaywidth(s)
    end

    local function pad(s, w)
    	return s .. string.rep(" ", w - width(s))
    end

    -- ( minus ) outside of '...' strings
    local function paren_balance(t)
    	local d, in_str = 0, false
    	for i = 1, #t do
    		local c = t:sub(i, i)
    		if c == "'" then
    			in_str = not in_str
    		elseif not in_str then
    			if c == "(" then
    				d = d + 1
    			elseif c == ")" then
    				d = d - 1
    			end
    		end
    	end
    	return d
    end

    local function is_blank(l)
    	return l:match("^%s*$") ~= nil
    end

    -- 1. body of a view, from the line after `AS` to the next GO / CREATE / ALTER
    local function indent_view_body(lines)
    	local out, in_head, in_body, body = {}, false, false, {}

    	local function flush()
    		local min
    		for _, l in ipairs(body) do
    			if not is_blank(l) then
    				local lead = #l:match("^%s*")
    				min = min and math.min(min, lead) or lead
    			end
    		end
    		for _, l in ipairs(body) do
    			out[#out + 1] = is_blank(l) and l or (INDENT .. l:sub(min + 1))
    		end
    		body, in_body = {}, false
    	end

    	for _, l in ipairs(lines) do
    		local u = l:upper()
    		if in_body then
    			if u:match("^%s*GO%s*$") or u:match("^%s*CREATE%s") or u:match("^%s*ALTER%s") then
    				flush()
    				out[#out + 1] = l
    			else
    				body[#body + 1] = l
    			end
    		else
    			out[#out + 1] = l
    			if
    				u:match("^%s*CREATE%s+OR%s+ALTER%s+VIEW%s")
    				or u:match("^%s*CREATE%s+VIEW%s")
    				or u:match("^%s*ALTER%s+VIEW%s")
    			then
    				in_head = true
    			elseif in_head and u:match("^%s*AS%s*$") then
    				in_head, in_body = false, true
    			end
    		end
    	end
    	if in_body then
    		flush()
    	end
    	return out
    end

    -- 2. `expr AS alias,` lines between SELECT and FROM, grouped while consecutive
    local function align_select_aliases(lines)
    	local out, in_select, group = {}, false, {}

    	local function flush()
    		local w = 0
    		for _, g in ipairs(group) do
    			w = math.max(w, width(g.expr))
    		end
    		for _, g in ipairs(group) do
    			out[g.idx] = g.indent .. pad(g.expr, w) .. " AS " .. g.alias
    		end
    		group = {}
    	end

    	for _, l in ipairs(lines) do
    		out[#out + 1] = l
    		local u = l:upper()
    		if u:match("^%s*SELECT%s*$") then
    			in_select = true
    		elseif u:match("^%s*FROM%s") or u:match("^%s*FROM$") then
    			flush()
    			in_select = false
    		elseif in_select then
    			local indent, expr, alias = l:match("^(%s*)(.-)%s+[Aa][Ss]%s+(.+)$")
    			if expr and expr ~= "" and expr:upper() ~= "END" and paren_balance(expr) == 0 then
    				group[#group + 1] = { idx = #out, indent = indent, expr = expr, alias = alias }
    			else
    				flush()
    			end
    		end
    	end
    	flush()
    	return out
    end

    -- 3. `<x> JOIN table AS alias ON a = b [AND ...]` lines, grouped while consecutive
    local function align_joins(lines)
    	local out, group = {}, {}

    	local function flush()
    		local wk, wt, wa, wl = 0, 0, 0, 0
    		for _, g in ipairs(group) do
    			wk, wt = math.max(wk, width(g.kw)), math.max(wt, width(g.tbl))
    			wa, wl = math.max(wa, width(g.alias)), math.max(wl, width(g.left))
    		end
    		for _, g in ipairs(group) do
    			out[g.idx] = g.indent
    				.. pad(g.kw, wk)
    				.. " "
    				.. pad(g.tbl, wt)
    				.. " AS "
    				.. pad(g.alias, wa)
    				.. " ON "
    				.. pad(g.left, wl)
    				.. " = "
    				.. g.right
    				.. g.rest
    		end
    		group = {}
    	end

    	for _, l in ipairs(lines) do
    		out[#out + 1] = l
    		local indent, kw, tbl, alias, left, right, rest =
    			l:match("^(%s*)(%u[%u ]-JOIN)%s+(%S+)%s+AS%s+(%S+)%s+ON%s+(%S+)%s*=%s*(%S+)(.*)$")
    		if kw then
    			group[#group + 1] = {
    				idx = #out,
    				indent = indent,
    				kw = kw,
    				tbl = tbl,
    				alias = alias,
    				left = left,
    				right = right,
    				rest = rest,
    			}
    		else
    			flush()
    		end
    	end
    	flush()
    	return out
    end

    return function(lines)
    	return align_joins(align_select_aliases(indent_view_body(lines)))
    end
  '';
  sqlValues = ''
    -- Column alignment for statements that carry values: INSERT ... VALUES, DECLARE,
    -- procedure/function parameters and SET @var = ...  Runs after sqlfluff (see
    -- plugins/conform.lua, formatter "align_sql_values"). Anything it can't parse
    -- safely is left exactly as it was.
    local function width(s)
    	return vim.fn.strdisplaywidth(s)
    end

    local function pad(s, w)
    	return s .. string.rep(" ", w - width(s))
    end

    -- "a, 'x,y', f(1, 2)" -> { "a", "'x,y'", "f(1, 2)" } (top-level commas only); nil if unbalanced
    local function split_cells(s)
    	local cells, cur, depth, in_str, i = {}, {}, 0, false, 1
    	while i <= #s do
    		local c = s:sub(i, i)
    		if in_str then
    			cur[#cur + 1] = c
    			if c == "'" then
    				if s:sub(i + 1, i + 1) == "'" then
    					cur[#cur + 1] = "'"
    					i = i + 1
    				else
    					in_str = false
    				end
    			end
    		elseif c == "'" then
    			in_str = true
    			cur[#cur + 1] = c
    		elseif c == "," and depth == 0 then
    			cells[#cells + 1] = vim.trim(table.concat(cur))
    			cur = {}
    		else
    			if c == "(" then
    				depth = depth + 1
    			elseif c == ")" then
    				depth = depth - 1
    				if depth < 0 then
    					return nil
    				end
    			end
    			cur[#cur + 1] = c
    		end
    		i = i + 1
    	end
    	if in_str or depth ~= 0 then
    		return nil
    	end
    	cells[#cells + 1] = vim.trim(table.concat(cur))
    	return cells
    end

    -- "(a, b)" row line -> cells, terminator ("," / ";" / "")
    local function parse_row(t)
    	local body, term = t:match("^%((.*)%)%s*([,;]?)$")
    	local cells = body and split_cells(body)
    	return cells, term
    end

    -- INSERT INTO t [(cols)] VALUES (..), (..); starting at lines[i]
    -- returns the replacement lines and the next index, or nil to leave it alone
    local function insert_block(lines, i)
    	local l = lines[i]
    	local lead, t = l:match("^(%s*)(.-)%s*$")
    	local tbl = t:match("^INSERT%s+INTO%s+([^%s%(]+)")
    	if not tbl then
    		return nil
    	end
    	local rest = vim.trim((t:gsub("^INSERT%s+INTO%s+[^%s%(]+", "", 1)))
    	local j, cols = i, nil

    	local function take_cols(s)
    		local c = s:match("^%b()")
    		if c then
    			cols = split_cells(c:sub(2, -2))
    			return vim.trim(s:sub(#c + 1))
    		end
    		return s
    	end

    	rest = take_cols(rest)
    	if rest == "" and not cols then
    		local nxt = lines[j + 1] and vim.trim(lines[j + 1])
    		if nxt and nxt:match("^%b()$") then
    			cols = split_cells(nxt:sub(2, -2))
    			j = j + 1
    		end
    	end
    	if rest == "" then
    		local nxt = lines[j + 1] and vim.trim(lines[j + 1])
    		if not (nxt and nxt:match("^VALUES")) then
    			return nil
    		end
    		j = j + 1
    		rest = vim.trim((nxt:gsub("^VALUES", "", 1)))
    	elseif rest:match("^VALUES") then
    		rest = vim.trim((rest:gsub("^VALUES", "", 1)))
    	else
    		return nil
    	end

    	local rows, n = {}, nil
    	local function add(row_text)
    		local cells, term = parse_row(row_text)
    		if not cells or (n and #cells ~= n) or (cols and #cells ~= #cols) then
    			return false
    		end
    		n = #cells
    		rows[#rows + 1] = { cells = cells, term = term }
    		return true
    	end
    	if rest ~= "" and not add(rest) then
    		return nil
    	end
    	while not (#rows > 0 and rows[#rows].term ~= ",") do
    		j = j + 1
    		local row = lines[j] and vim.trim(lines[j])
    		if not row or not add(row) then
    			return nil
    		end
    	end
    	if cols and #cols ~= n then
    		return nil
    	end

    	local w = {}
    	local function measure(cells)
    		for k, c in ipairs(cells) do
    			w[k] = math.max(w[k] or 0, width(c))
    		end
    	end
    	for _, r in ipairs(rows) do
    		measure(r.cells)
    	end
    	if cols then
    		measure(cols)
    	end
    	local function fmt(cells)
    		local parts = {}
    		for k, c in ipairs(cells) do
    			parts[k] = k < #cells and pad(c .. ",", w[k] + 1) .. " " or c
    		end
    		return "(" .. table.concat(parts) .. ")"
    	end

    	local out = { lead .. "INSERT INTO " .. tbl }
    	if cols then
    		out[#out + 1] = lead .. "    " .. fmt(cols)
    	end
    	out[#out + 1] = lead .. "VALUES"
    	for _, r in ipairs(rows) do
    		out[#out + 1] = lead .. "    " .. fmt(r.cells) .. r.term
    	end
    	return out, j + 1
    end

    -- DECLARE @a INT = 1;  /  proc parameters:  @a INT = NULL,
    -- aligns name / type / rest over a run of consecutive such lines
    local function parse_decl(l, in_header)
    	local lead, name, tail = l:match("^(%s*)DECLARE%s+(@[%w_]+)%s+(.-)%s*$")
    	local kind = "DECLARE"
    	if not name and in_header then
    		lead, name, tail = l:match("^(%s+)(@[%w_]+)%s+(.-)%s*$")
    		kind = ""
    	end
    	if not name then
    		return nil
    	end
    	local ty = tail:match("^([%w_%.]+%s*%b())") or tail:match("^([%w_%.]+)")
    	if not ty or tail:upper():match("^TABLE") then
    		return nil
    	end
    	return { lead = lead, kind = kind, name = name, type = ty, rest = vim.trim(tail:sub(#ty + 1)) }
    end

    local function flush_decls(group, out)
    	local wn, wt = 0, 0
    	for _, d in ipairs(group) do
    		wn, wt = math.max(wn, #d.name), math.max(wt, width(d.type))
    	end
    	for _, d in ipairs(group) do
    		local line = d.lead .. (d.kind ~= "" and d.kind .. " " or "") .. pad(d.name, wn)
    		if d.rest == "" then
    			line = line .. " " .. d.type
    		elseif d.rest:match("^[,;]") then
    			line = line .. " " .. d.type .. d.rest
    		else
    			line = line .. " " .. pad(d.type, wt) .. " " .. d.rest
    		end
    		out[#out + 1] = line
    	end
    end

    -- SET @a = 1; consecutive lines get their "=" aligned
    local function flush_sets(group, out)
    	local w = 0
    	for _, s in ipairs(group) do
    		w = math.max(w, #s.name)
    	end
    	for _, s in ipairs(group) do
    		out[#out + 1] = s.lead .. "SET " .. pad(s.name, w) .. " = " .. s.value
    	end
    end

    -- UPDATE ... SET a = 1,\n    bb = 2  ->  "=" aligned (the SET line and its continuation lines)
    local COL = '([%w_%.%[%]"]+)'
    local function update_set(lines, i)
    	-- "UPDATE t SET a = 1, b = 2" on one line: SET moves to its own line first
    	local up, setpart = lines[i]:match("^(%s*UPDATE%s+%S+)%s+(SET%s.*)$")
    	if up then
    		local tmp = vim.list_slice(lines, i)
    		tmp[1] = up:match("^%s*") .. setpart
    		local r, n = update_set(tmp, 1)
    		if not r then
    			return nil
    		end
    		table.insert(r, 1, up)
    		return r, i + n - 1
    	end
    	local lead, col, val = lines[i]:match("^(%s*)SET%s+" .. COL .. "%s*=%s*(.-)%s*$")
    	local rows, j
    	local cells = lead and split_cells(val)
    	if cells and #cells > 1 and cells[#cells] ~= "" then
    		-- several assignments on the SET line: one per line
    		rows, j = { { col = col, val = cells[1] .. "," } }, i
    		for k = 2, #cells do
    			local c, v = cells[k]:match("^" .. COL .. "%s*=%s*(.+)$")
    			if not c then
    				return nil
    			end
    			rows[#rows + 1] = { col = c, val = k < #cells and v .. "," or v }
    		end
    	elseif cells then
    		rows, j = { { col = col, val = val } }, i
    	elseif lines[i]:match("^%s*SET%s*$") then
    		lead, rows, j = lines[i]:match("^(%s*)"), {}, i
    	else
    		return nil
    	end
    	while #rows == 0 or (rows[#rows].val:sub(-1) == ",") do
    		local c, v = (lines[j + 1] or ""):match("^%s+" .. COL .. "%s*=%s*(.-)%s*$")
    		if not c or not split_cells(v) then
    			break
    		end
    		rows[#rows + 1] = { col = c, val = v }
    		j = j + 1
    	end
    	if #rows == 0 then
    		return nil
    	end
    	local w = 0
    	for _, r in ipairs(rows) do
    		w = math.max(w, width(r.col))
    	end
    	local out = {}
    	local bare = lines[i]:match("^%s*SET%s*$")
    	if bare then
    		out[1] = lead .. "SET"
    	end
    	for k, r in ipairs(rows) do
    		local prefix = (k == 1 and not bare) and (lead .. "SET ") or (lead .. "    ")
    		out[#out + 1] = prefix .. pad(r.col, w) .. " = " .. r.val
    	end
    	return out, j + 1
    end

    -- SELECT\n    expr AS alias,  ->  the AS keywords line up (one target per line)
    local function select_aliases(lines, i)
    	local t = vim.trim(lines[i]):upper()
    	if not (t == "SELECT" or t == "SELECT DISTINCT" or t:match("^SELECT TOP %d+$")) then
    		return nil
    	end
    	local base = #lines[i]:match("^%s*")
    	local j, first = i, nil
    	local items = {}
    	while lines[j + 1] and vim.trim(lines[j + 1]) ~= "" and #lines[j + 1]:match("^%s*") > base do
    		j = j + 1
    		local lead = lines[j]:match("^%s*")
    		first = first or #lead
    		if #lead == first then
    			local expr, alias, comma = lines[j]:match('^%s+(.-)%s+AS%s+([%w_%[%]"]+)(,?)%s*$')
    			local ue = expr and expr:upper()
    			if expr and ue ~= "END" and expr:sub(1, 1) ~= ")" and split_cells(expr) then
    				items[#items + 1] = { idx = j, lead = lead, expr = expr, alias = alias, comma = comma }
    			end
    		end
    	end
    	if #items == 0 then
    		return nil
    	end
    	local w = 0
    	for _, it in ipairs(items) do
    		w = math.max(w, width(it.expr))
    	end
    	local repl = {}
    	for _, it in ipairs(items) do
    		repl[it.idx] = it.lead .. pad(it.expr, w) .. " AS " .. it.alias .. it.comma
    	end
    	local out = { lines[i] }
    	for k = i + 1, j do
    		out[#out + 1] = repl[k] or lines[k]
    	end
    	return out, j + 1
    end

    return function(lines)
    	local out, i, in_header = {}, 1, false
    	local decls, sets = {}, {}
    	local function flush()
    		if #decls > 0 then
    			flush_decls(decls, out)
    			decls = {}
    		end
    		if #sets > 0 then
    			flush_sets(sets, out)
    			sets = {}
    		end
    	end

    	while i <= #lines do
    		local l = lines[i]
    		local t = vim.trim(l)
    		local d = parse_decl(l, in_header)
    		local lead, name, value = l:match("^(%s*)SET%s+(@[%w_]+)%s*=%s*(.-)%s*$")

    		if d then
    			if #sets > 0 then
    				flush()
    			end
    			decls[#decls + 1] = d
    			i = i + 1
    		elseif name then
    			if #decls > 0 then
    				flush()
    			end
    			sets[#sets + 1] = { lead = lead, name = name, value = value }
    			i = i + 1
    		else
    			flush()
    			if
    				t:upper():match("^CREATE%s+PROC")
    				or t:upper():match("^CREATE%s+OR%s+ALTER%s+PROC")
    				or t:upper():match("^CREATE%s+FUNCTION")
    				or t:upper():match("^ALTER%s+PROC")
    				or t:upper():match("^CREATE%s+OR%s+ALTER%s+FUNCTION")
    			then
    				in_header = true
    			elseif t:upper():match("^AS$") or t:upper():match("^BEGIN") or t:upper():match("^RETURNS") then
    				in_header = false
    			end
    			local block, nxt = update_set(lines, i)
    			if not block then
    				block, nxt = select_aliases(lines, i)
    			end
    			if not block then
    				block, nxt = insert_block(lines, i)
    			end
    			if block then
    				vim.list_extend(out, block)
    				i = nxt
    			else
    				out[#out + 1] = l
    				i = i + 1
    			end
    		end
    	end
    	flush()
    	return out
    end
  '';
  sqlSignatures = ''
    -- Signature help for T-SQL without a language server (mssql_ls returns an
    -- empty signatureHelp even when connected). Signatures come from:
    --   * CREATE [OR ALTER] FUNCTION/PROCEDURE in the current buffer and in
    --     <project root>/sql/*.sql (re-read when a file's mtime changes)
    --   * a short built-in table below
    -- at_cursor() returns { pre, active, post } (label split around the active
    -- parameter) or nil when the cursor isn't inside a known call.
    local M = {}

    local builtins = {
    	DATEDIFF = "datepart, startdate, enddate",
    	DATEADD = "datepart, number, date",
    	DATEPART = "datepart, date",
    	DATENAME = "datepart, date",
    	EOMONTH = "start_date, [month_to_add]",
    	COALESCE = "expression1, expression2, ...",
    	ISNULL = "check_expression, replacement_value",
    	NULLIF = "expression1, expression2",
    	IIF = "boolean_expression, true_value, false_value",
    	CONVERT = "data_type, expression, [style]",
    	TRY_CONVERT = "data_type, expression, [style]",
    	FORMAT = "value, format, [culture]",
    	CONCAT = "string1, string2, ...",
    	SUBSTRING = "expression, start, length",
    	REPLACE = "string, pattern, replacement",
    	REPLICATE = "string, count",
    	ROUND = "numeric_expression, length, [function]",
    	STRING_AGG = "expression, separator",
    	ENCRYPTBYPASSPHRASE = "passphrase, cleartext",
    	DECRYPTBYPASSPHRASE = "passphrase, ciphertext",
    	ENCRYPTBYKEY = "key_guid, cleartext",
    	KEY_GUID = "key_name",
    	OBJECT_ID = "object_name, [object_type]",
    }

    local function strip_comments(text)
    	return (text:gsub("/%*.-%*/", ""):gsub("%-%-[^\n]*", ""))
    end

    local function trim(s)
    	return (s:gsub("^%s+", ""):gsub("%s+$", ""))
    end

    -- split on commas outside (), [] and '...'
    local function split_top(s)
    	local parts, depth, instr, start = {}, 0, false, 1
    	for i = 1, #s do
    		local c = s:sub(i, i)
    		if instr then
    			if c == "'" then
    				instr = false
    			end
    		elseif c == "'" then
    			instr = true
    		elseif c == "(" or c == "[" then
    			depth = depth + 1
    		elseif c == ")" or c == "]" then
    			depth = depth - 1
    		elseif c == "," and depth == 0 then
    			parts[#parts + 1] = trim(s:sub(start, i - 1))
    			start = i + 1
    		end
    	end
    	parts[#parts + 1] = trim(s:sub(start))
    	return parts
    end

    local function key(name)
    	return (name:gsub("^.*%.", ""):gsub("[%[%]]", ""):lower())
    end

    local function parse_defs(text, defs)
    	text = strip_comments(text)
    	local low, init = text:lower(), 1
    	while true do
    		local s1, e1, k1, n1 = low:find("create%s+or%s+alter%s+(%a+)%s+([%w_%.%[%]]+)", init)
    		local s2, e2, k2, n2 = low:find("create%s+(%a+)%s+([%w_%.%[%]]+)", init)
    		local e, kind, name
    		if s1 and (not s2 or s1 <= s2) then
    			e, kind, name = e1, k1, n1
    		elseif s2 then
    			e, kind, name = e2, k2, n2
    		else
    			break
    		end
    		init = e + 1
    		if kind == "function" or kind == "procedure" or kind == "proc" then
    			local rest = text:sub(e + 1)
    			local body
    			if rest:match("^%s*%(") then
    				local open = rest:find("%(")
    				local depth, close = 0, nil
    				for i = open, #rest do
    					local c = rest:sub(i, i)
    					if c == "(" then
    						depth = depth + 1
    					elseif c == ")" then
    						depth = depth - 1
    						if depth == 0 then
    							close = i
    							break
    						end
    					end
    				end
    				body = close and rest:sub(open + 1, close - 1)
    			else
    				local as_at = rest:lower():find("%f[%w]as%f[%W]")
    				body = as_at and rest:sub(1, as_at - 1)
    			end
    			if body then
    				local params = {}
    				for _, p in ipairs(split_top(body)) do
    					p = p:gsub("%s+", " ")
    					if p:sub(1, 1) == "@" then
    						params[#params + 1] = p
    					end
    				end
    				if #params > 0 then
    					defs[key(name)] = {
    						name = text:sub(e - #name + 1, e):gsub("^.*%.", ""),
    						params = params,
    						proc = kind ~= "function",
    					}
    				end
    			end
    		end
    	end
    end

    local cache = {} -- path -> { mtime, defs }

    local function project_defs(buf)
    	local defs = {}
    	local root = vim.fs.root(buf, { ".git", ".sqlfluff" })
    	if root then
    		for _, f in ipairs(vim.fn.glob(root .. "/sql/*.sql", false, true)) do
    			local st = vim.uv.fs_stat(f)
    			if st and st.size < 1024 * 1024 then
    				local c = cache[f]
    				if not c or c.mtime ~= st.mtime.sec then
    					c = { mtime = st.mtime.sec, defs = {} }
    					local fh = io.open(f, "r")
    					if fh then
    						parse_defs(fh:read("*a"), c.defs)
    						fh:close()
    					end
    					cache[f] = c
    				end
    				for k, v in pairs(c.defs) do
    					defs[k] = v
    				end
    			end
    		end
    	end
    	parse_defs(table.concat(vim.api.nvim_buf_get_lines(buf, 0, -1, false), "\n"), defs)
    	return defs
    end

    local function lookup(defs, name)
    	local d = defs[key(name)]
    	if d then
    		return d.name, d.params, d.proc
    	end
    	local b = builtins[name:upper()]
    	if b then
    		return name:upper(), split_top(b), false
    	end
    end

    local function make(name, params, idx, proc)
    	idx = math.min(idx, #params)
    	local open, close = proc and " " or "(", proc and "" or ")"
    	local pre = name .. open .. table.concat(params, ", ", 1, idx - 1)
    	if idx > 1 then
    		pre = pre .. ", "
    	end
    	local post = idx < #params and (", " .. table.concat(params, ", ", idx + 1)) or ""
    	return { pre = pre, active = params[idx], post = post .. close }
    end

    function M.at_cursor()
    	local buf = vim.api.nvim_get_current_buf()
    	local row, col = unpack(vim.api.nvim_win_get_cursor(0))
    	local lines = vim.api.nvim_buf_get_lines(buf, math.max(0, row - 40), row, false)
    	lines[#lines] = lines[#lines]:sub(1, col)
    	local text = table.concat(lines, "\n")
    	local defs = project_defs(buf)

    	-- walk the text up to the cursor keeping a stack of open parentheses
    	local stack, instr = {}, false
    	for i = 1, #text do
    		local c = text:sub(i, i)
    		if instr then
    			if c == "'" then
    				instr = false
    			end
    		elseif c == "'" then
    			instr = true
    		elseif c == "(" then
    			local name = text:sub(1, i - 1):match("([%w_%.%[%]]+)%s*$")
    			stack[#stack + 1] = { name = name, idx = 1 }
    		elseif c == ")" then
    			stack[#stack] = nil
    		elseif c == "," and #stack > 0 then
    			stack[#stack].idx = stack[#stack].idx + 1
    		end
    	end
    	for i = #stack, 1, -1 do
    		local f = stack[i]
    		if f.name then
    			local name, params, proc = lookup(defs, f.name)
    			if name then
    				return make(name, params, f.idx, proc)
    			end
    		end
    	end

    	-- EXEC proc a, b, ... on the cursor line (no parentheses)
    	local line = lines[#lines]
    	local pname, args = line:match("[Ee][Xx][Ee][Cc][Uu]?[Tt]?[Ee]?%s+([%w_%.%[%]]+)%s+(.*)$")
    	if pname then
    		local name, params, proc = lookup(defs, pname)
    		if name and proc then
    			return make(name, params, #split_top(args), true)
    		end
    	end
    end

    return M
  '';

  # sqls: per-project .sqls.json, T-SQL skip, GODEBUG.
  sqlsConfig = ''
        			vim.lsp.config("sqls", {
        				-- Don't even start sqls on T-SQL buffers (GO batches, DECLARE @x,
        				-- `-- tsql` marker): its mssql driver is broken and it has no
        				-- connection there anyway. Skipping on_dir() prevents the start.
        				root_dir = function(bufnr, on_dir)
        					for _, line in ipairs(vim.api.nvim_buf_get_lines(bufnr, 0, -1, false)) do
        						local l = line:lower()
        						if
        							l:match("^%s*go%s*$")
        							or l:match("^%s*declare%s+@")
        							or l:match("^%s*%-%-%s*t?sql%s*$")
        							or l:match("^%s*%-%-%s*mssql%s*$")
        						then
        							return
        						end
        					end
        					local root = vim.fs.root(bufnr, { ".sqls.json", "config.yml", ".git" })
        					if root then
        						on_dir(root)
        					end
        				end,
        				-- Go 1.23+ rejects certs with a negative serial number, which is
        				-- exactly what azure-sql-edge self-signs on first boot, so every
        				-- connection dies in the TLS handshake. Opt this process back into
        				-- the old behaviour rather than relying on GODEBUG from the shell.
        				cmd_env = { GODEBUG = "x509negativeserial=1" },
        				before_init = function(params, config)
        					local root = config.root_dir
        					if root == nil or root == vim.NIL then
        						root = params.rootPath
        					end
        					if root == nil or root == vim.NIL then
        						return
        					end
        					local file = root .. "/.sqls.json"
        					if vim.fn.filereadable(file) == 1 then
        						local ok, conn = pcall(vim.json.decode, table.concat(vim.fn.readfile(file), "\n"))
        						if not ok then
        							vim.notify("sqls: bad .sqls.json: " .. tostring(conn), vim.log.levels.ERROR)
        							return
        						end
        						params.initializationOptions = vim.tbl_extend(
        							"force",
        							params.initializationOptions or {},
        							{ connectionConfig = conn }
        						)
        						return
        					end

        					-- No project config: fall back to a `--pgsql`/`--tsql` marker
        					-- comment on one of the first few lines of the buffer that
        					-- started this client, instead of silently inheriting whatever
        					-- driver happens to be default in ~/.config/sqls/config.yml.
        					local dialect_drivers = {
        						pgsql = "postgresql",
        						postgres = "postgresql",
        						postgresql = "postgresql",
        						tsql = "mssql",
        						mssql = "mssql",
        						mysql = "mysql",
        						sqlite = "sqlite3",
        						sqlite3 = "sqlite3",
        					}
        					for _, line in ipairs(vim.api.nvim_buf_get_lines(0, 0, 5, false)) do
        						local marker = line:match("^%s*%-%-%s*(%a+)%s*$")
        						local driver = marker and dialect_drivers[marker:lower()]
        						if driver then
        							params.initializationOptions = vim.tbl_extend(
        								"force",
        								params.initializationOptions or {},
        								{ connectionConfig = { driver = driver } }
        							)
        							return
        						end
        					end
    					-- Dialect default: no project config and no marker comment.
    					if vim.g.sql_default_driver then
    						params.initializationOptions = vim.tbl_extend(
    							"force",
    							params.initializationOptions or {},
    							{ connectionConfig = { driver = vim.g.sql_default_driver } }
    						)
    					end
        				end,
        			})
  '';
  # sqls only parses MySQL/Postgres/SQLite style SQL; detach it on T-SQL.
  tsqlDetach = ''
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
  '';

  # Vim's regex syntax knows T-SQL; tree-sitter-sql doesn't.
  tsqlSyntax = pkgs.writeTextDir "after/syntax/sql.vim" ''
    " T-SQL (SQL Server / SSMS) reserved keywords.
    " Base syntax/sqloracle.vim (loaded by syntax/sql.vim) is Oracle-flavored and
    " is missing most of these; add them into its existing highlight groups
    " instead of inventing new ones. `syn case ignore` is already set upstream.

    syn keyword sqlStatement backup bulk checkpoint dbcc deny deallocate
    syn keyword sqlStatement execute exec fetch goto kill merge open
    syn keyword sqlStatement print raiserror reconfigure restore restrict
    syn keyword sqlStatement return revert setuser shutdown throw
    syn keyword sqlStatement close cursor declare use waitfor writetext readtext
    syn keyword sqlStatement updatetext dump load try_convert

    syn keyword sqlKeyword authorization break browse clustered coalesce
    syn keyword sqlKeyword collate compute constraint
    " `contained` is also a syn option name, so as the last word of a keyword list it
    " would silently make the whole line contained-only; match it separately.
    syn match sqlKeyword "\<contained\>"
    syn keyword sqlKeyword continue database distributed double dbcc errlvl
    syn keyword sqlKeyword external fillfactor foreign freetext freetexttable
    syn keyword sqlKeyword holdlock identity identity_insert identitycol nocheck
    syn keyword sqlKeyword nonclustered nullif offsets opendatasource openquery
    syn keyword sqlKeyword openrowset openxml over percent pivot unpivot plan
    syn keyword sqlKeyword proc procedure public replication rowcount
    syn keyword sqlKeyword rowguidcol rule save schema securityaudit
    syn keyword sqlKeyword semantickeyphrasetable semanticsimilaritydetailstable
    syn keyword sqlKeyword semanticsimilaritytable session_user system_user
    syn keyword sqlKeyword statistics tablesample textsize top tran transaction
    syn keyword sqlKeyword trigger with within external national varying go
    syn keyword sqlKeyword current_date current_time current_timestamp
    syn keyword sqlKeyword current_user linked nolock readpast readcommitted
    syn keyword sqlKeyword readuncommitted repeatableread serializable
    syn keyword sqlKeyword rowlock tablock tablockx paglock updlock xlock
    syn keyword sqlKeyword output identity_insert

    syn keyword sqlOperator all any some between freetext exists
    syn match sqlOperator "\<contains\>"
    syn keyword sqlOperator is like escape in and or not
    syn keyword sqlOperator union intersect except cross apply outer inner
    syn keyword sqlOperator left right full join

    syn keyword sqlType bigint bit char cursor date datetime datetime2
    syn keyword sqlType datetimeoffset decimal float geography geometry
    syn keyword sqlType hierarchyid image int money nchar ntext numeric
    syn keyword sqlType nvarchar real rowversion smalldatetime smallint
    syn keyword sqlType smallmoney sql_variant table time timestamp tinyint
    syn keyword sqlType uniqueidentifier varbinary varchar xml

    syn keyword sqlStatement while try catch

    " OFFSET/FETCH paging, window-function frames, and the trigger pseudo-tables.
    syn keyword sqlKeyword offset next only partition range unbounded
    syn keyword sqlKeyword preceding following ties recompile maxdop option
    syn keyword sqlKeyword sequence synonym columnstore cascade filestream
    syn keyword sqlKeyword inserted deleted

    syn keyword sqlFunction try_cast try_convert isnull string_agg iif
    syn keyword sqlFunction newid isjson json_value json_query
    " Date/time
    syn keyword sqlFunction dateadd datediff datepart datename getdate
    syn keyword sqlFunction getutcdate sysdatetime sysutcdatetime eomonth
    syn keyword sqlFunction datefromparts datetimefromparts isdate
    " String
    syn keyword sqlFunction concat concat_ws string_split string_escape
    syn keyword sqlFunction quotename patindex charindex stuff replicate
    syn keyword sqlFunction reverse datalength len format
    " Window / ranking
    syn keyword sqlFunction row_number rank dense_rank ntile lag lead
    syn keyword sqlFunction first_value last_value percentile_cont
    syn keyword sqlFunction percentile_disc count_big
    " Metadata and error handling
    syn keyword sqlFunction scope_identity ident_current object_id object_name
    syn keyword sqlFunction schema_name db_name suser_sname checksum hashbytes
    syn keyword sqlFunction error_message error_number error_severity
    syn keyword sqlFunction error_state error_line error_procedure xact_state
    syn keyword sqlFunction choose try_parse parse isnumeric

    syn match sqlSpecial "@@\w\+"
    syn match sqlSpecial "@\w\+"
    syn match sqlIdentifier "\[[^][]*\]"
    hi def link sqlSpecial Identifier
    hi def link sqlIdentifier Identifier

    " Constraint / DCL / trigger words that neither the Oracle base file nor the
    " lists above cover (PRIMARY KEY, REFERENCES, CREATE LOGIN, AFTER INSERT...).
    syn keyword sqlKeyword primary key references login role password member
    syn keyword sqlKeyword enable disable after instead of for
    syn keyword sqlStatement insert
  '';
in
{
  options.myConfig.apps.editors.neovim.languages.sql = {
    enable = lib.mkEnableOption "SQL support in Neovim";

    dialect = lib.mkOption {
      type = lib.types.enum [
        "tsql"
        "postgres"
        "mysql"
        "sqlite"
        "ansi"
      ];
      default = "tsql";
      description = ''
        SQL dialect the config is tuned for. It sets the `sqlfluff --dialect`
        used on save (this overrides a `dialect` in a project's .sqlfluff) and
        the sqls driver used when a project has no .sqls.json. `tsql` also
        enables the SQL Server extras: sqlserver-nvim, T-SQL keyword
        highlighting, local signature help and sqls detaching on T-SQL
        buffers.
      '';
    };
  };

  config = lib.mkIf (config.myConfig.apps.editors.neovim.enable && cfg.enable) {
    programs.nvf.settings.vim = {
      languages.sql = {
        enable = true;
        lsp.servers = [ "sqls" ];
        # Vim's regex syntax (after/syntax/sql.vim) knows T-SQL; tree-sitter-sql doesn't.
        treesitter.enable = false;
      };

      extraPackages = [ pkgs.sqlfluff ];

      luaConfigRC.sql = inputs.nvf.lib.nvim.dag.entryAnywhere (
        lib.concatStringsSep "\n" (
          [
            "vim.g.sql_dialect = ${toLua { } dialect}"
            (preload "sql_layout" sqlLayout)
            (preload "sql_values" sqlValues)
            (preload "sql_signatures" sqlSignatures)
            sqlsConfig
          ]
          ++ lib.optional (defaultDriver != null) "vim.g.sql_default_driver = ${toLua { } defaultDriver}"
          ++ lib.optional isTsql tsqlDetach
        )
      );
      extraPlugins.tsql-syntax = lib.mkIf isTsql { package = tsqlSyntax; };

      # <C-s> menu: connect, run query, ... (SQL Tools Service for SQL Server)
      extraPlugins.sqlserver-nvim = lib.mkIf isTsql {
        package = pkgs.vimUtils.buildVimPlugin {
          pname = "sqlserver-nvim";
          version = "git";
          src = inputs.plugin-sqlserver;
          doCheck = false;
        };
        setup = ''
          require("sqlserver").setup({
            keymap_prefix = "<C-s>",
            lsp_settings = {
              intelliSense = {
                enableIntellisense = true,
                enableSuggestions = true,
                lowerCaseSuggestions = false,
                enableErrorChecking = true,
                enableQuickInfo = true,
              },
              query = {
                batchSeparator = "GO",
                displayBitAsNumber = true,
                arithAbort = true,
                concatNullYieldsNull = true,
                ansiDefaults = false,
                quotedIdentifier = true,
                ansiNullDefaultOn = true,
                ansiPadding = true,
                ansiWarnings = true,
                ansiNulls = true,
                transactionIsolationLevel = "READ UNCOMMITTED",
                deadlockPriority = "Normal",
              },
              format = {
                useBracketForIdentifiers = false,
                placeCommasBeforeNextStatement = false,
                placeSelectStatementReferencesOnNewLine = true,
                keywordCasing = "Uppercase",
                datatypeCasing = "Uppercase",
                alignColumnDefinitionsInColumns = true,
              },
              piiLogging = false,
            },
          })
        '';
      };
      extraPlugins.vim-easy-align.package = pkgs.vimPlugins.vim-easy-align;

      keymaps = [
        {
          mode = [
            "n"
            "x"
          ];
          key = "ga";
          action = "<Plug>(EasyAlign)";
          noremap = false;
          desc = "Easy align";
        }
      ];

      formatter.conform-nvim.setupOpts = {
        formatters_by_ft.sql = [
          "sqlfluff"
          "align_sql_columns"
          "align_sql_values"
          "sql_layout"
        ];
        formatters.sqlfluff.args = [
          "fix"
          "--dialect"
          dialect
          "-"
        ];
        formatters.sqlfluff.exit_codes = [
          0
          1
        ];
        # Run after sqlfluff, which collapses every run of spaces to one.
        formatters.sql_layout.format = mkLuaInline ''
          function(_, _, lines, callback)
          					callback(nil, require("sql_layout")(lines))
          				end
        '';
        formatters.align_sql_values.format = mkLuaInline ''
          function(_, _, lines, callback)
          					callback(nil, require("sql_values")(lines))
          				end
        '';
        formatters.align_sql_columns.format = mkLuaInline ''
          function(_, _, lines, callback)
          					-- ( minus ) outside of '...' strings
          					local function paren_balance(t)
          						local d, in_str, i = 0, false, 1
          						while i <= #t do
          							local c = t:sub(i, i)
          							if in_str then
          								if c == "'" then
          									if t:sub(i + 1, i + 1) == "'" then
          										i = i + 1
          									else
          										in_str = false
          									end
          								end
          							elseif c == "'" then
          								in_str = true
          							elseif c == "(" then
          								d = d + 1
          							elseif c == ")" then
          								d = d - 1
          							end
          							i = i + 1
          						end
          						return d
          					end

          					-- a CHECK (...) that spans several lines is joined back into one line first,
          					-- so the layout below is rebuilt from scratch (idempotent)
          					local function join_open_checks(ls)
          						local res, i = {}, 1
          						while i <= #ls do
          							local cur = ls[i]
          							if
          								cur:upper():match("^%s*CONSTRAINT.-%f[%w]CHECK%s*%(")
          								or cur:upper():match("^%s*CHECK%s*%(")
          							then
          								while paren_balance(cur) > 0 and ls[i + 1] do
          									i = i + 1
          									cur = cur .. " " .. vim.trim(ls[i])
          								end
          								cur = cur:gsub("%(%s+", "("):gsub("%s+%)", ")")
          							end
          							res[#res + 1] = cur
          							i = i + 1
          						end
          						return res
          					end

          					-- "a AND b OR c BETWEEN 1 AND 5" -> { "a", "b", "c BETWEEN 1 AND 5" }, { "AND", "OR" }
          					-- (top level only; the AND of a BETWEEN is not a separator)
          					local function split_bool(s)
          						local parts, ops, start, depth, in_str, between, i = {}, {}, 1, 0, false, false, 1
          						local u = s:upper()
          						while i <= #s do
          							local c = s:sub(i, i)
          							if in_str then
          								if c == "'" then
          									if s:sub(i + 1, i + 1) == "'" then
          										i = i + 1
          									else
          										in_str = false
          									end
          								end
          							elseif c == "'" then
          								in_str = true
          							elseif c == "(" then
          								depth = depth + 1
          							elseif c == ")" then
          								depth = depth - 1
          							elseif depth == 0 and not s:sub(i - 1, i - 1):match("[%w_]") then
          								if u:match("^BETWEEN%f[%W]", i) then
          									between = true
          								elseif u:match("^AND%f[%W]", i) then
          									if between then
          										between = false
          									else
          										parts[#parts + 1] = vim.trim(s:sub(start, i - 1))
          										ops[#ops + 1] = "AND"
          										i = i + 2
          										start = i + 1
          									end
          								elseif u:match("^OR%f[%W]", i) then
          									parts[#parts + 1] = vim.trim(s:sub(start, i - 1))
          									ops[#ops + 1] = "OR"
          									i = i + 1
          									start = i + 1
          								end
          							end
          							i = i + 1
          						end
          						parts[#parts + 1] = vim.trim(s:sub(start))
          						return parts, ops
          					end

          					lines = join_open_checks(lines)
          					local skip = {
          						CONSTRAINT = true,
          						PRIMARY = true,
          						FOREIGN = true,
          						UNIQUE = true,
          						CHECK = true,
          						INDEX = true,
          						REFERENCES = true,
          						ON = true,
          					}
          					local out, block, in_table = {}, nil, false

          					local function flush()
          						if not block then
          							return
          						end
          						local wn, wt = 0, 0
          						for _, c in ipairs(block) do
          							wn, wt = math.max(wn, #c.name), math.max(wt, #c.type)
          						end
          						for _, c in ipairs(block) do
          							local line = c.indent .. c.name .. string.rep(" ", wn - #c.name + 1) .. c.type
          							if c.rest ~= "" then
          								-- a bare trailing comma hugs the type, no padding before it
          								line = line
          									.. (c.rest:sub(1, 1) == "," and "" or string.rep(" ", wt - #c.type + 1))
          									.. c.rest
          							end
          							out[c.idx] = line
          						end
          						block = nil
          					end

          					local cons_kw =
          						{ PRIMARY = true, UNIQUE = true, CHECK = true, FOREIGN = true, DEFAULT = true }
          					local cons_lead -- indent of the CONSTRAINT line currently being laid out
          					for _, l in ipairs(lines) do
          						table.insert(out, l)
          						local lead = l:match("^%s*")
          						local t = l:match("^%s*(.-)%s*$")
          						local first = t:match("^(%u+)")
          						local is_head = t:match("^CONSTRAINT%s")
          							or t:match("^ADD%s+CONSTRAINT%s")
          							or t:match("^ALTER%s+TABLE%s.-%sADD%s+CONSTRAINT%s")
          						local function emit(def)
          							-- FOREIGN KEY (...) REFERENCES ... gets one more line, everything else stays whole
          							local fk, refs = def:match("^(FOREIGN%s+KEY%s*%b())%s+(REFERENCES.*)$")
          							local chk = def:match("^CHECK%s*%b()")
          							local parts, ops
          							if chk then
          								parts, ops = split_bool(chk:match("%((.*)%)$"))
          							end
          							if parts and #parts > 1 then
          								-- CHECK (\n  a AND\n  b\n) : one condition per line, operator last
          								table.insert(out, cons_lead .. "    CHECK (")
          								for k, part in ipairs(parts) do
          									table.insert(
          										out,
          										cons_lead .. "        " .. part .. (ops[k] and (" " .. ops[k]) or "")
          									)
          								end
          								table.insert(out, cons_lead .. "    )" .. def:sub(#chk + 1))
          							elseif fk then
          								table.insert(out, cons_lead .. "    " .. fk)
          								table.insert(out, cons_lead .. "    " .. refs)
          							else
          								table.insert(out, cons_lead .. "    " .. def)
          							end
          						end
          						if is_head then
          							-- every constraint: name on the first line, definition indented 4 deeper below
          							cons_lead = lead
          							local pre, post = t:match("^(.-CONSTRAINT%s+%S+)%s+(.+)$")
          							local kw = post and post:match("^(%u+)")
          							if kw and cons_kw[kw] then
          								out[#out] = lead .. pre
          								emit(post)
          							end
          						elseif cons_lead and (first == "REFERENCES" or cons_kw[first]) then
          							-- definition already on its own line (e.g. sqlfluff re-indented it): re-indent
          							table.remove(out)
          							emit(t)
          						else
          							cons_lead = nil
          							if not in_table then
          								local low = l:lower()
          								if
          									low:match("^%s*create%s+table.*%(%s*$")
          									or low:match("^%s*declare%s+@[%w_]+%s+table%s*%(%s*$")
          									or low:match("^%s*create%s+type%s.-%sas%s+table%s*%(%s*$")
          								then
          									in_table, block = true, {}
          								end
          							elseif l:match("^%s*%)") then
          								flush()
          								in_table = false
          							else
          								local indent, name, tail = l:match('^(%s+)([%w_%[%]"]+)%s+(.-)%s*$')
          								if name and not skip[name:upper()] then
          									local ty, rest = tail:match("^([%w_]+%s*%b())%s*(.*)$")
          									if not ty then
          										ty, rest = tail:match("^([%w_]+)%s*(.*)$")
          									end
          									if ty then
          										table.insert(block, {
          											idx = #out,
          											indent = indent,
          											name = name,
          											type = ty,
          											rest = rest,
          										})
          									end
          								end
          							end
          						end
          					end
          					flush()
          					callback(nil, out)
          				end
        '';
      };
    };
  };
}
