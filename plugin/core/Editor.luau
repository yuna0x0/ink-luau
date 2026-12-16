--!strict

-- Lex one line at a time. Half-written ink must still be editable while
-- the compiler waits for a closing delimiter.
local Editor = {}

export type Symbol = { name: string, kind: string }
export type Row =
	{ text: string, rich: string, block: boolean, nextBlock: boolean, symbol: Symbol? }
export type Document = { rows: { Row }, longest: number, offsets: { number } }
export type Completion = { start: number, stop: number, items: { Symbol } }

local word = "[%w_\128-\255]"
local escapes =
	{ ["&"] = "&amp;", ["<"] = "&lt;", [">"] = "&gt;", ['"'] = "&quot;", ["'"] = "&apos;" }
local function escape(text: string): string
	return (string.gsub(text, [=[[&<>"']]=], escapes))
end

local keywords: { [string]: string } = {
	VAR = "Variable",
	CONST = "Constant",
	LIST = "List",
	EXTERNAL = "External",
	INCLUDE = "File",
	TODO = "Note",
}

local function lex(line: string, block: boolean): Row
	local result: Row = { text = line, rich = "", block = block, nextBlock = false }
	local rich: { string } = {}
	local pos = 1
	local function span(last: number, role: string?)
		local text = escape(string.sub(line, pos, last))
		table.insert(rich, if role then `<font color="{role}">{text}</font>` else text)
		pos = last + 1
	end
	local first = string.find(line, "%S")
	local logic = false
	local depth = 0
	local tag = false
	while pos <= #line do
		local pair = string.sub(line, pos, pos + 1)
		local ch = string.sub(line, pos, pos)
		if block or pair == "/*" then
			local close = string.find(line, "*/", if block then pos else pos + 2, true)
			block = close == nil
			span(if close then close + 1 else #line, "comment")
		elseif pair == "//" then
			span(#line, "comment")
		elseif ch == "\\" then
			span(pos + 1)
		elseif pos == first and ch == "=" then
			local equals, body = string.match(line, "^(=+)%s*(.*)", pos)
			local name, count = string.gsub(body or "", "^function%s+", "")
			local id = string.match(name, "^" .. word .. "+")
			if id then
				result.symbol = {
					name = id,
					kind = if count > 0
						then "Function"
						elseif equals == "=" then "Stitch"
						else "Knot",
				}
			end
			local comment = string.find(line, "/[/*]", pos)
			span(if comment then comment - 1 else #line, "knot")
		elseif pair == "->" or pair == "<-" or pair == "<>" then
			local _, last = string.find(line, "^..%s*" .. word .. "*", pos)
			span(last or pos + 1, "divert")
		elseif pos == first and string.find(ch, "[+*%-]") then
			local _, last, identifier = string.find(line, "^[+*%-%s]+%((" .. word .. "+)%)", pos)
			if identifier then
				result.symbol = { name = identifier, kind = "Label" }
			end
			span(last or pos, "choice")
		elseif pos == first and ch == "~" then
			logic = true
			local temp = string.match(line, "^~%s*temp%s+(" .. word .. "+)", pos)
			if temp then
				result.symbol = { name = temp, kind = "Temporary" }
			end
			span(pos, "keyword")
		elseif ch == "#" then
			tag = true
			span(pos, "tag")
		elseif ch == "{" or ch == "}" then
			depth = math.max(0, depth + (if ch == "{" then 1 else -1))
			span(pos, "keyword")
		elseif (logic or depth > 0) and ch == '"' then
			span(string.find(line, '"', pos + 1, true) or #line, "string")
		elseif string.find(ch, word) then
			local token = string.match(line, "^" .. word .. "+", pos) :: string
			local kind = keywords[token]
			if pos == first and kind then
				local id = string.match(line, "^%s+(" .. word .. "+)", pos + #token)
				if id and kind ~= "File" and kind ~= "Note" then
					result.symbol = { name = id, kind = kind }
				end
				logic = true
				span(pos + #token - 1, "keyword")
			else
				span(
					pos + #token - 1,
					if depth > 0 or logic then "variable" elseif tag then "tag" else nil
				)
			end
		else
			span(pos, if tag then "tag" else nil)
		end
	end
	result.rich = table.concat(rich)
	result.nextBlock = block
	return result
end

-- Rows name syntax roles instead of colors, so a theme change needs no rescan.
-- Quotes in the source are escaped, so the pattern only matches markup.
function Editor.color(rich: string, syntax: { [string]: string }): string
	return (
		string.gsub(rich, 'color="(%l+)"', function(role)
			return `color="#{syntax[role]}"`
		end)
	)
end

function Editor.scan(text: string, previous: Document?): Document
	local rows: { Row } = {}
	local offsets: { number } = {}
	local longest, offset = 0, 1
	local block = false
	for i, line in string.split(text, "\n") do
		local old = if previous then previous.rows[i] else nil
		local row = if old
				and old.text == line
				and old.block == block
			then old
			else lex(line, block)
		rows[i] = row
		offsets[i] = offset
		offset += #line + 1
		longest = math.max(longest, #line)
		block = row.nextBlock
	end
	return { rows = rows, longest = longest, offsets = offsets }
end

function Editor.position(doc: Document, cursor: number): (number, number)
	local lo, hi = 1, #doc.rows
	while lo < hi do
		local mid = math.ceil((lo + hi) / 2)
		if doc.offsets[mid] <= cursor then
			lo = mid
		else
			hi = mid - 1
		end
	end
	return lo, math.max(0, cursor - doc.offsets[lo])
end

-- The column to show for a byte offset in a row: characters, counted from one
function Editor.column(row: Row, offset: number): number
	return (utf8.len(string.sub(row.text, 1, offset)) or offset) + 1
end

function Editor.symbols(docs: { [string]: Document }): { Symbol }
	local symbols: { Symbol } = {}
	for name, doc in docs do
		table.insert(symbols, { kind = "File", name = name })
		for _, row in doc.rows do
			if row.symbol then
				table.insert(symbols, row.symbol)
			end
		end
	end
	for _, name in
		{
			"TURNS",
			"TURNS_SINCE",
			"READ_COUNT",
			"CHOICE_COUNT",
			"RANDOM",
			"SEED_RANDOM",
			"LIST_COUNT",
			"LIST_ALL",
			"LIST_RANGE",
			"LIST_RANDOM",
			"MIN",
			"MAX",
			"INT",
			"FLOAT",
		}
	do
		table.insert(symbols, { kind = "Function", name = name })
	end
	for _, name in { "END", "DONE" } do
		table.insert(symbols, { kind = "Divert", name = name })
	end
	table.sort(symbols, function(a: Symbol, b: Symbol)
		return a.name < b.name
	end)
	return symbols
end

-- TextBox.CursorPosition is a one-based byte offset.
function Editor.complete(doc: Document, cursor: number, symbols: { Symbol }): Completion?
	if cursor < 1 then
		return nil
	end
	local row, col = Editor.position(doc, cursor)
	local line = doc.rows[row]
	local left = string.sub(line.text, 1, col)
	if line.block or string.find(left, "//", 1, true) then
		return nil
	end
	local file = string.match(left, "^%s*INCLUDE%s+(.*)$")
	local prefix = file or string.match(left, word .. "*$") or ""
	local before = string.sub(left, 1, #left - #prefix)
	local divert = string.match(before, "%->%s*$") or string.match(before, "<%-%s*$")
	if not (file or divert or string.find(before, "{[^}]*$") or string.match(before, "^%s*~")) then
		return nil
	end
	local suffix = string.match(line.text, if file then "^%S*" else "^" .. word .. "*", col + 1)
		or ""
	local items: { Symbol } = {}
	local seen: { [string]: boolean } = {}
	for _, item in symbols do
		local kind = item.kind
		if (file ~= nil) ~= (kind == "File") then
			continue
		end
		if
			divert
			and not (
				kind == "Divert"
				or kind == "Knot"
				or kind == "Stitch"
				or kind == "Label"
				or kind == "Variable"
			)
		then
			continue
		end
		if
			seen[item.name]
			or string.lower(string.sub(item.name, 1, #prefix)) ~= string.lower(prefix)
			or item.name == prefix .. suffix
		then
			continue
		end
		table.insert(items, item)
		seen[item.name] = true
		if #items == 6 then
			break
		end
	end
	if #items == 0 then
		return nil
	end
	return { start = cursor - #prefix, stop = cursor + #suffix, items = items }
end

function Editor.apply(text: string, completion: Completion, item: Symbol): (string, number)
	local after = string.sub(text, completion.stop)
	local insert = item.name
	local cursor = completion.start + #insert
	if (item.kind == "Function" or item.kind == "External") and string.sub(after, 1, 1) ~= "(" then
		insert ..= "()"
		cursor += 1
	end
	return string.sub(text, 1, completion.start - 1) .. insert .. after, cursor
end

return Editor
