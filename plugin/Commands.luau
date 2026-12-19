--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
See LICENSE in the root of the source tree.
]]

local Controls = require(script.Parent.Controls)
local Editing = require(script.Parent.core.Editing)
local Search = require(script.Parent.core.Search)
local Language = require(script.Parent.core.Language)
local SearchBox = require(script.Parent.SearchBox)
local UI = require(script.Parent.UI)
local px = UDim2.fromOffset

return function(
	root: Frame,
	parent: Frame,
	scroll: ScrollingFrame,
	menu: any,
	history: () -> Editing.History,
	apply: (boolean) -> (),
	highlight: ({ number }, number, Search.Scope?) -> (),
	onSearch: (boolean) -> ()
)
	local bar = UI.frame(parent, "Search", px(0, 0), UDim2.new(1, 0, 0, 38), "panel")
	bar.ZIndex = 9
	local expand = Controls.button(root, bar, "expand", px(5, 5), 26)
	local queryLines: SearchBox.Lines, valueLines: SearchBox.Lines
	-- Studio blurs Find before the arrow gets InputBegan. Keep the border
	-- and the invisible history rows intact across this one focus transfer.
	local function keepFind(input: InputObject?): boolean
		if not input or not bar.Visible or queryLines.text() ~= "" then
			return false
		end
		local kind = input.UserInputType
		if kind ~= Enum.UserInputType.MouseButton1 and kind ~= Enum.UserInputType.Touch then
			return false
		end
		local point, origin, size = input.Position, expand.AbsolutePosition, expand.AbsoluteSize
		local x, y = point.X - origin.X, point.Y - origin.Y
		return x >= 0 and x < size.X and y >= 0 and y < size.Y
	end
	local function options(parentFrame: Frame, pos: UDim2): TextButton
		local button = Controls.button(
			root,
			parentFrame,
			"expand",
			pos,
			24,
			nil,
			Language.text("fieldOptions")
		)
		button.Name = "Options"
		local icon = button:FindFirstChild("Icon") :: Frame
		icon.Rotation = 90
		return button
	end
	local query = Controls.field(bar, "find", px(37, 5), UDim2.new(1, -310, 0, 27), keepFind)
	local queryOptions = options(bar, UDim2.new(1, -268, 0, 6))
	local case = Controls.button(root, bar, "matchCase", UDim2.new(1, -240, 0, 5), 26)
	local word = Controls.button(root, bar, "wholeWord", UDim2.new(1, -212, 0, 5), 26)
	local count = UI.text(bar, "Count", "", UDim2.new(1, -184, 0, 5), px(66, 27), "muted", nil, 15)
	count.TextXAlignment = Enum.TextXAlignment.Center
	local previous = Controls.button(root, bar, "previousMatch", UDim2.new(1, -116, 0, 5), 26)
	local nextButton = Controls.button(root, bar, "nextMatch", UDim2.new(1, -88, 0, 5), 26)
	local scopeButton = Controls.button(root, bar, "findSelection", UDim2.new(1, -60, 0, 5), 26)
	local close = Controls.button(root, bar, "close", UDim2.new(1, -32, 0, 5), 26)
	local row = UI.row(bar, "Replacement", px(37, 37), UDim2.new(1, -46, 0, 31))
	local value = Controls.field(row, "replace", px(0, 0), px(0, 27))
	UI.fill(value)
	local valueOptions = options(row, px(0, 0))
	local one = UI.fit(row, "Replace", Language.text("replace"), 27)
	local all = UI.fit(row, "ReplaceAll", Language.text("all"), 27)
	local list = row:FindFirstChildOfClass("UIListLayout") :: UIListLayout
	list.VerticalAlignment = Enum.VerticalAlignment.Top
	local exact, whole = false, false
	local hits: { number } = {}
	local searching = false
	local scope: Search.Scope? = nil
	local function layout(open: boolean, replace: boolean)
		bar.Visible = open
		row.Visible = replace
		local icon = expand:FindFirstChild("Icon") :: Frame
		icon.Rotation = if replace then 90 else 0
		-- Each field is as high as its lines of text. One line gives 38 and 73.
		local first, second = queryLines.height(), valueLines.height()
		row.Position = px(37, first + 12)
		row.Size = UDim2.new(1, -46, 0, second)
		local top = if not open then 0 elseif replace then first + second + 19 else first + 11
		bar.Size = UDim2.new(1, 0, 0, top)
		scroll.Position = px(0, top)
		scroll.Size = UDim2.new(1, 0, 1, -top)
		if searching ~= open then
			searching = open
			onSearch(open)
		end
	end
	local function resized()
		layout(bar.Visible, row.Visible)
	end

	local function mark(button: TextButton, enabled: boolean)
		button.Selected = enabled
		Controls.tint(button, if enabled then "accent" else "muted")
		local stroke = button:FindFirstChildOfClass("UIStroke")
		if not stroke then
			stroke = UI.make("UIStroke", button, { ApplyStrokeMode = Enum.ApplyStrokeMode.Border })
			UI.paint(stroke :: UIStroke, "Color", "accent")
		end
		(stroke :: UIStroke).Enabled = enabled
	end
	-- Keep Find and Replace from splitting a joined emoji or a combining sequence.
	-- A UTF-8 literal can only start at a code point, so remember inner starts only.
	local indexed: string? = nil
	local interior: { [number]: boolean } = {}
	local function dismiss()
		if searching then
			queryLines.remember(true)
		end
		scope = nil
		mark(scopeButton, false)
		layout(false, false)
		hits = {}
		indexed, interior = nil, {}
		highlight({}, 0, nil)
		menu.hide()
	end
	local function refresh()
		if not bar.Visible then
			return
		end
		local text = history().now.text
		if indexed ~= text then
			if scope and indexed and not Search.resize(scope, indexed, text) then
				dismiss()
				return
			end
			indexed = text
			interior = {}
			if string.find(text, "[\128-\255]") then
				for first, last in utf8.graphemes(text) do
					local nextByte = if last > first then utf8.offset(text, 2, first) else nil
					while nextByte and nextByte <= last do
						interior[nextByte] = true
						nextByte = utf8.offset(text, 2, nextByte)
					end
				end
			end
		end
		local sought = queryLines.text()
		hits = Search.matches(text, sought, exact, whole, interior, scope)
		UI.paint(query, "TextColor3", if #hits > 0 or sought == "" then "text" else "error")
		for _, button in { one, all, previous, nextButton } do
			button.Interactable = #hits > 0
			button.TextTransparency = if #hits == 0 then 0.45 else 0
		end
		highlight(hits, #sought, scope)
	end

	local function current(): number
		local s = history().now
		local a, b = Editing.range(s)
		local index = Search.lowerBound(hits, a)
		local sought = queryLines.text()
		return if hits[index] == a and b - a == #sought then index else 0
	end
	local function syncCount()
		if not bar.Visible then
			return
		end
		-- The scope can still be cleared after replacing the last match.
		local s = history().now
		scopeButton.Interactable = scope ~= nil or s.cursor ~= s.anchor
		local sought = queryLines.text()
		local n = current()
		count.Text = if sought == "" then "" else tostring(n) .. "/" .. #hits
	end

	local function move(step: number, start: number?)
		local h = history()
		local size = #queryLines.text()
		local origin = if start
			then { text = h.now.text, cursor = start, anchor = start }
			else h.now
		local index = Search.index(hits, size, origin, step)
		if index then
			local at = hits[index]
			Editing.selectRange(h, at + size, at)
			apply(false)
		end
		syncCount()
	end
	local function updateQuery()
		if bar.Visible then
			refresh()
			move(0)
		end
	end
	queryLines = SearchBox.new(query, queryOptions, menu, resized, updateQuery, keepFind)
	valueLines = SearchBox.new(value, valueOptions, menu, resized, nil)
	layout(false, false)

	local function search(replace: boolean, inSelection: boolean?)
		local s = history().now
		local first, limit = Editing.range(s)
		local start: number? = nil
		if inSelection then
			if first == limit then
				return
			end
			-- Capture the source range before the first match takes its place.
			scope = { first = first, limit = limit }
			mark(scopeButton, true)
			start = first
		elseif not searching or (not scope and first ~= limit and current() == 0) then
			local seed, at = Search.seed(s)
			if seed ~= "" then
				queryLines.set(seed)
				start = at
			end
		end
		layout(true, replace or (searching and row.Visible))
		refresh()
		move(0, start)
		if replace and queryLines.text() ~= "" then
			valueLines.focus(true)
		else
			queryLines.focus(true)
		end
	end
	local function toggleScope()
		if scope then
			scope = nil
			mark(scopeButton, false)
			updateQuery()
			queryLines.focus()
		else
			search(false, true)
		end
	end
	scopeButton.Activated:Connect(toggleScope)
	local function leave()
		dismiss()
		apply(true)
	end
	local function navigate(step: number)
		if not searching then
			if queryLines.text() == "" then
				search(false)
				return
			end
			layout(true, false)
			refresh()
		end
		queryLines.remember()
		move(step)
	end
	local function replace()
		if #hits == 0 then
			return
		end
		queryLines.remember()
		valueLines.remember()
		local h = history()
		move(0)
		Editing.record(h, Editing.replace(h.now, valueLines.text()))
		apply(false)
		move(0)
	end
	one.Activated:Connect(replace)
	all.Activated:Connect(function()
		if #hits == 0 then
			return
		end
		queryLines.remember()
		valueLines.remember()
		local h = history()
		Editing.record(h, Search.replaceAll(h.now, hits, #queryLines.text(), valueLines.text()))
		apply(false)
		syncCount()
	end)
	-- Restore native focus on press. Only a completed click toggles the row.
	expand.InputBegan:Connect(function(input)
		local kind = input.UserInputType
		if
			(kind == Enum.UserInputType.MouseButton1 or kind == Enum.UserInputType.Touch)
			and queryLines.text() == ""
		then
			queryLines.focus()
		end
	end)
	expand.Activated:Connect(function()
		layout(true, not row.Visible)
		if row.Visible and queryLines.text() ~= "" then
			valueLines.focus(true)
		elseif not query:IsFocused() then
			queryLines.focus(true)
		end
	end)
	case.Activated:Connect(function()
		exact = not exact
		mark(case, exact)
		refresh()
		move(0)
	end)
	word.Activated:Connect(function()
		whole = not whole
		mark(word, whole)
		refresh()
		move(0)
	end)
	previous.Activated:Connect(function()
		navigate(-1)
	end)
	nextButton.Activated:Connect(function()
		navigate(1)
	end)
	close.Activated:Connect(leave)
	for _, field in { query, value } do
		local lines = if field == query then queryLines else valueLines
		field.FocusLost:Connect(function(enter, input)
			if not bar.Visible then
				return
			end
			if enter then
				local action = lines.enter(input)
				if action == "next" then
					navigate(1)
				elseif action == "previous" then
					navigate(-1)
				elseif action == "replace" then
					replace()
				end
			elseif input and input.KeyCode == Enum.KeyCode.Escape then
				leave()
			end
		end)
	end
	local function command(key: string)
		local h = history()
		if key == "findSelection" then
			toggleScope()
			return
		elseif key == "find" or key == "replace" then
			search(key == "replace")
			return
		elseif key == "nextMatch" or key == "previousMatch" then
			navigate(if key == "nextMatch" then 1 else -1)
			return
		end
		if key == "undo" or key == "redo" then
			Editing.undo(h, key == "redo")
		elseif key == "selectAll" then
			Editing.selectRange(h, #h.now.text + 1, 1)
		elseif
			key == "indent"
			or key == "outdent"
			or key == "comment"
			or key == "duplicateLines"
		then
			Editing.record(h, Editing.lines(h.now, key))
		else
			return
		end
		apply(true)
	end
	-- Studio may handle shortcuts itself. These commands also have menu entries
	-- and bindable plugin actions.
	local function shortcut(input: InputObject): boolean
		if input.UserInputType ~= Enum.UserInputType.Keyboard then
			return false
		end
		local key = input.KeyCode
		local ctrl = input:IsModifierKeyDown(Enum.ModifierKey.Ctrl)
		local meta = input:IsModifierKeyDown(Enum.ModifierKey.Meta)
		local alt = input:IsModifierKeyDown(Enum.ModifierKey.Alt)
		if key == Enum.KeyCode.F3 or (meta and key == Enum.KeyCode.G) then
			navigate(if input:IsModifierKeyDown(Enum.ModifierKey.Shift) then -1 else 1)
		elseif (ctrl or meta) and key == Enum.KeyCode.F then
			search(alt)
		elseif (ctrl or meta) and key == Enum.KeyCode.H then
			search(true)
		elseif (ctrl or (meta and alt)) and key == Enum.KeyCode.L then
			toggleScope()
		else
			return false
		end
		return true
	end
	for _, field in { query, value } do
		field.InputBegan:Connect(function(input)
			if field:IsFocused() and not shortcut(input) and input.KeyCode == Enum.KeyCode.Tab then
				apply(true)
			end
		end)
	end
	local function show(at: Vector2, edit: boolean, jump: (() -> ())?)
		local items: { Controls.Item } = {}
		local h = history()
		local function add(key: string, disabled: boolean?, section: boolean?)
			table.insert(items, {
				key = key,
				disabled = disabled,
				section = section,
				action = function()
					command(key)
				end,
			})
		end
		if edit then
			add("undo", #h.past == 0)
			add("redo", #h.future == 0)
			add("selectAll", nil, true)
			add("duplicateLines")
			add("comment")
			add("indent")
			add("outdent")
			add("find", nil, true)
			add("replace")
			add("findSelection", not scope and h.now.cursor == h.now.anchor)
			add("nextMatch")
			add("previousMatch")
		else
			if jump then
				table.insert(items, { key = "definition", action = jump })
			end
			add("find")
			add("findSelection", not scope and h.now.cursor == h.now.anchor)
			add("selectAll")
		end
		menu.show(at, items, if edit then 288 else 250)
	end
	return {
		show = show,
		command = command,
		shortcut = shortcut,
		-- The toolbar button closes an open search bar. Shortcuts and menus only open it.
		toggleSearch = function()
			if searching then
				leave()
			else
				search(false)
			end
		end,
		close = dismiss,
		searchHistory = {
			counts = function()
				return queryLines.historyCount(), valueLines.historyCount()
			end,
			clear = function(find: boolean, replace: boolean)
				if find then
					queryLines.clearHistory()
				end
				if replace then
					valueLines.clearHistory()
				end
			end,
		},
		searching = function(): boolean
			return searching
		end,
		update = refresh,
		syncCount = syncCount,
		reset = function()
			queryLines.reset()
			valueLines.reset()
			exact, whole = false, false
			mark(case, false)
			mark(word, false)
		end,
	}
end
