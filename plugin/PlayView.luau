--!strict

local Language = require(script.Parent.core.Language)
local Preview = require(script.Parent.core.Preview)
local UI = require(script.Parent.UI)
local px = UDim2.fromOffset

return function(parent: Frame, onReplay: ({ Preview.Step }) -> ())
	local bar = UI.frame(parent, "Tabs", px(0, 0), UDim2.new(1, 0, 0, 40), "panel")
	local buttons = UI.row(bar, "Row", px(4, 0), UDim2.new(1, -10, 1, 0))
	local play = UI.fit(buttons, "Play", Language.text("play"), 32, "flat")
	local state = UI.fit(buttons, "State", Language.text("state"), 32, "flat")
	UI.fill(UI.make("Frame", buttons, { Name = "Space" }))
	local back = UI.fit(buttons, "Back", Language.text("back"), 30)
	local restart = UI.fit(buttons, "Restart", Language.text("restart"), 30)
	local function underline(button: TextButton): Frame
		return UI.frame(button, "Selected", UDim2.new(0, 0, 1, 2), UDim2.new(1, 0, 0, 2), "accent")
	end
	local playing, inspected = underline(play), underline(state)
	local scroll = UI.scroll(parent, "Transcript", px(0, 41), UDim2.new(1, 0, 1, -41))
	scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	scroll.ScrollingDirection = Enum.ScrollingDirection.Y
	UI.make("UIPadding", scroll, {
		PaddingLeft = UDim.new(0, 18),
		PaddingRight = UDim.new(0, 16),
		PaddingTop = UDim.new(0, 18),
		PaddingBottom = UDim.new(0, 24),
	})
	UI.make(
		"UIListLayout",
		scroll,
		{ SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 10) }
	)
	local inspecting = false
	local session: Preview.Session? = nil
	local lastPath: { Preview.Step } = {}
	local empty = Language.text("emptyPreview")
	local order = 0
	local function nextRow(control: GuiObject)
		order += 1
		control.LayoutOrder = order
		control.AutomaticSize = Enum.AutomaticSize.Y
	end
	local function paragraph(text: string, color: string, size: number, font: Enum.Font?)
		local label =
			UI.text(scroll, "Line", text, px(0, 0), UDim2.fromScale(1, 0), color, font, size)
		label.TextTruncate = Enum.TextTruncate.None
		label.TextWrapped = true
		label.LineHeight = 1.15
		nextRow(label)
	end
	local function inspect(current: Preview.Session)
		for i, field in Preview.inspect(current) do
			if i == 1 then
				paragraph(Language.text("story"), "dim", 12, Enum.Font.GothamBold)
			elseif i == 5 then
				paragraph(Language.text("variables"), "dim", 12, Enum.Font.GothamBold)
			end
			local row = UI.frame(scroll, "Field", px(0, 0), UDim2.new(1, 0, 0, 24), "panel")
			row.BackgroundTransparency = 1
			local name = UI.text(row, "Key", field[1], px(0, 0), UDim2.new(0.45, 0, 0, 22), "muted")
			local value = UI.text(
				row,
				"Value",
				field[2],
				UDim2.fromScale(0.45, 0),
				UDim2.new(0.55, 0, 0, 22),
				"success",
				Enum.Font.Code,
				16
			)
			for _, label in { name, value } do
				label.TextTruncate = Enum.TextTruncate.None
				label.TextWrapped = true
				label.AutomaticSize = Enum.AutomaticSize.Y
			end
			nextRow(row)
		end
	end
	local function render()
		UI.clear(scroll)
		order = 0
		playing.Visible = not inspecting
		inspected.Visible = inspecting
		UI.paint(play, "TextColor3", if inspecting then "muted" else "accent")
		UI.paint(state, "TextColor3", if inspecting then "accent" else "muted")
		local current = session
		back.Visible = current ~= nil and #current.path > 0
		restart.Visible = current ~= nil
		if not current then
			paragraph(empty, "muted", 15)
			return
		end
		if current.busy then
			paragraph(Language.text("playing"), "muted", 15)
			return
		end
		if inspecting and not current.failure then
			inspect(current)
		else
			for _, line in current.lines do
				if line.text ~= "" then
					local choice = string.sub(line.text, 1, #"›") == "›"
					paragraph(
						line.text,
						if choice then "accent" else "text",
						if choice then 15 else 18
					)
				end
				if #line.tags > 0 then
					paragraph("# " .. table.concat(line.tags, "   # "), "muted", 14, Enum.Font.Code)
				end
			end
			for _, warning in current.warnings do
				paragraph(warning, "warning", 14)
			end
			if current.failure then
				paragraph(current.failure, "error", 14)
			else
				local choices = current.story.currentChoices
				if #choices > 0 then
					paragraph(Language.text("choices"), "dim", 12, Enum.Font.GothamBold)
					for _, choice in choices do
						local button = UI.button(
							scroll,
							"Choice" .. choice.index,
							choice.text,
							px(0, 0),
							UDim2.new(1, 0, 0, 40),
							"choice"
						)
						button.TextXAlignment = Enum.TextXAlignment.Left
						UI.make("UIPadding", button, {
							PaddingLeft = UDim.new(0, 12),
							PaddingRight = UDim.new(0, 12),
							PaddingTop = UDim.new(0, 9),
							PaddingBottom = UDim.new(0, 9),
						})
						nextRow(button)
						button.Activated:Connect(function()
							if session ~= current or current.busy then
								return
							end
							Preview.choose(current, choice.index)
							render()
						end)
					end
				else
					paragraph(Language.text("endOfStory"), "muted", 14)
				end
			end
		end
		task.defer(function()
			if scroll.Parent then
				scroll.CanvasPosition = Vector2.new(
					0,
					if inspecting
						then 0
						else math.max(
							0,
							scroll.AbsoluteCanvasSize.Y - scroll.AbsoluteWindowSize.Y
						)
				)
			end
		end)
	end
	play.Activated:Connect(function()
		inspecting = false
		render()
	end)
	state.Activated:Connect(function()
		inspecting = true
		render()
	end)
	restart.Activated:Connect(function()
		onReplay({})
	end)
	back.Activated:Connect(function()
		if not session then
			return
		end
		local path = table.clone(session.path)
		table.remove(path)
		onReplay(path)
	end)
	return {
		update = function(story: any, message: string?, path: { Preview.Step }?)
			lastPath = path or (if session then session.path else lastPath)
			session = if story then Preview.start(story, lastPath) else nil
			empty = message or Language.text("fixSource")
			if session then
				Preview.tick(session)
			end
			render()
		end,
		tick = function()
			if session and session.busy then
				Preview.tick(session)
				if not session.busy then
					render()
				end
			end
		end,
	}
end
