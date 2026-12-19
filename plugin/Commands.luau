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
local UI = require(script.Parent.UI)
local px = UDim2.fromOffset

return function(
	root: Frame,
	parent: Frame,
	scroll: ScrollingFrame,
	menu: any,
	history: () -> Editing.History,
	apply: (boolean) -> (),
	highlight: ({ number }, number) -> (),
	onSearch: (boolean) -> ()
)
	local bar = UI.frame(parent, "Search", px(0, 0), UDim2.new(1, 0, 0, 38), "panel")
	bar.ZIndex = 9
	local expand = Controls.button(root, bar, "expand", px(5, 5), 26)
	local query = Controls.field(bar, "find", px(37, 5), UDim2.new(1, -273, 0, 27))
	local case = Controls.button(root, bar, "matchCase", UDim2.new(1, -228, 0, 5), 26)
	local word = Controls.button(root, bar, "wholeWord", UDim2.new(1, -196, 0, 5), 26)
	local count = UI.text(bar, "Count", "", UDim2.new(1, -167, 0, 5), px(66, 27), "muted", nil, 15)
	count.TextXAlignment = Enum.TextXAlignment.Center
	local previous = Controls.button(root, bar, "previousMatch", UDim2.new(1, -97, 0, 5), 26)
	local nextButton = Controls.button(root, bar, "nextMatch", UDim2.new(1, -65, 0, 5), 26)
	local close = Controls.button(root, bar, "close", UDim2.new(1, -33, 0, 5), 26)
	local row = UI.row(bar, "Replacement", px(37, 37), UDim2.new(1, -46, 0, 31))
	local value = Controls.field(row, "replace", px(0, 0), px(0, 27))
	UI.fill(value)
	local one = UI.fit(row, "Replace", Language.text("replace"), 27)
	local all = UI.fit(row, "ReplaceAll", Language.text("all"), 27)
	local exact, whole = false, false
	local hits: { number } = {}
	local searching = false
	local function layout(open: boolean, replace: boolean)
		bar.Visible = open
		row.Visible = replace
		local icon = expand:FindFirstChild("Icon") :: Frame
		icon.Rotation = if replace then 90 else 0
		local top = if not open then 0 elseif replace then 73 else 38
		bar.Size = UDim2.new(1, 0, 0, top)
		scroll.Position = px(0, top)
		scroll.Size = UDim2.new(1, 0, 1, -top)
		if searching ~= open then
			searching = open
			onSearch(open)
		end
	end
	layout(false, false)
	local function mark(button: TextButton, enabled: boolean)
		local stroke = button:FindFirstChildOfClass("UIStroke")
		if not stroke then
			stroke = UI.make("UIStroke", button, { ApplyStrokeMode = Enum.ApplyStrokeMode.Border })
			UI.paint(stroke :: UIStroke, "Color", "accent")
		end
		(stroke :: UIStroke).Enabled = enabled
	end
	-- Keep Find and Replace from splitting a joined emoji or a combining sequence.
	-- A UTF-8 literal can only start at a code point, so remember inner starts only.
	local indexed = ""
	local interior: { [number]: boolean } = {}
	local function refresh()
		if not bar.Visible then
			return
		end
		local text = history().now.text
		if indexed ~= text then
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
		hits = Search.matches(text, query.Text, exact, whole, interior)
		UI.paint(query, "TextColor3", if #hits > 0 or query.Text == "" then "text" else "error")
		for _, button in { one, all, previous, nextButton } do
			button.Interactable = #hits > 0
			button.TextTransparency = if #hits == 0 then 0.45 else 0
		end
		highlight(hits, #query.Text)
	end

	local function syncCount()
		if not bar.Visible then
			return
		end
		local s = history().now
		local a, b = Editing.range(s)
		local index = Search.lowerBound(hits, a)
		local n = if hits[index] == a and b - a == #query.Text then index else 0
		count.Text = if query.Text == "" then "" else tostring(n) .. "/" .. #hits
	end

	local function move(step: number)
		local h = history()
		local index = Search.index(hits, #query.Text, h.now, step)
		if index then
			local at = hits[index]
			Editing.selectRange(h, at + #query.Text, at)
			apply(false)
		end
		syncCount()
	end
	local function search(replace: boolean)
		local selected = Editing.selected(history().now)
		if selected ~= "" and not string.find(selected, "\n") then
			query.Text = selected
		end
		layout(true, replace)
		refresh()
		move(0)
		local target = if replace and query.Text ~= "" then value else query
		target:CaptureFocus()
		target.CursorPosition = #target.Text + 1
		target.SelectionStart = 1
	end
	local function dismiss()
		layout(false, false)
		hits = {}
		indexed, interior = "", {}
		highlight({}, 0)
		menu.hide()
	end
	local function leave()
		dismiss()
		apply(true)
	end
	local function replace()
		if #hits == 0 then
			return
		end
		local h = history()
		move(0)
		Editing.record(h, Editing.replace(h.now, value.Text))
		apply(false)
		move(0)
	end
	one.Activated:Connect(replace)
	all.Activated:Connect(function()
		if #hits == 0 then
			return
		end
		local h = history()
		Editing.record(h, Search.replaceAll(h.now, hits, #query.Text, value.Text))
		apply(false)
		syncCount()
	end)
	expand.Activated:Connect(function()
		layout(true, not row.Visible)
		local field = if row.Visible then value else query
		field:CaptureFocus()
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
		move(-1)
	end)
	nextButton.Activated:Connect(function()
		move(1)
	end)
	close.Activated:Connect(leave)
	query:GetPropertyChangedSignal("Text"):Connect(function()
		if bar.Visible then
			refresh()
			move(0)
		end
	end)
	for _, field in { query, value } do
		field.FocusLost:Connect(function(enter, input)
			if not bar.Visible then
				return
			end
			if enter then
				if field == query then
					move(
						if input and input:IsModifierKeyDown(Enum.ModifierKey.Shift) then -1 else 1
					)
				else
					replace()
				end
				field:CaptureFocus()
			elseif input and input.KeyCode == Enum.KeyCode.Escape then
				leave()
			end
		end)
	end
	local function command(key: string)
		local h = history()
		if key == "find" or key == "replace" then
			search(key == "replace")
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
		else
			if jump then
				table.insert(items, { key = "definition", action = jump })
			end
			add("find")
			add("selectAll")
		end
		menu.show(at, items, if edit then 288 else 250)
	end
	return {
		show = show,
		command = command,
		-- The toolbar button closes an open search bar. Shortcuts and menus only open it.
		toggleSearch = function()
			if searching then
				leave()
			else
				search(false)
			end
		end,
		close = dismiss,
		searching = function(): boolean
			return searching
		end,
		update = refresh,
		syncCount = syncCount,
		reset = function()
			query.Text = ""
			value.Text = ""
			exact, whole = false, false
			mark(case, false)
			mark(word, false)
		end,
	}
end
