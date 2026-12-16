--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
See LICENSE in the root of the source tree.
]]

local Language = require(script.Parent.core.Language)
local Preview = require(script.Parent.core.Preview)
local TaggedLine = require(script.Parent.TaggedLine)
local UI = require(script.Parent.UI)
local px = UDim2.fromOffset

return function(parent: Frame, onReplay: ({ Preview.Step }) -> ())
	local bar = UI.frame(parent, "Tabs", px(0, 0), UDim2.new(1, 0, 0, 40), "panel")
	local buttons = UI.row(bar, "Row", px(5, 0), px(0, 40))
	buttons.AutomaticSize = Enum.AutomaticSize.X
	local play = UI.fit(buttons, "Play", Language.text("play"), 32, "flat")
	local state = UI.fit(buttons, "State", Language.text("state"), 32, "flat")
	local controls = UI.row(bar, "Playback", UDim2.new(1, -6, 0, 0), px(0, 40))
	controls.AutomaticSize = Enum.AutomaticSize.X
	controls.AnchorPoint = Vector2.new(1, 0)
	local back = UI.fit(controls, "Back", Language.text("back"), 32)
	local restart = UI.fit(controls, "Restart", Language.text("restart"), 32)
	local function underline(button: TextButton): Frame
		return UI.frame(button, "Selected", UDim2.new(0, 0, 1, 2), UDim2.new(1, 0, 0, 2), "accent")
	end
	local playing, inspected = underline(play), underline(state)
	local scroll = UI.scroll(parent, "Transcript", px(0, 41), UDim2.new(1, 0, 1, -41))
	-- Allow for Back before the first choice, so revealing it cannot push
	-- the transcript down a row in a narrow panel.
	local hasChoices = false
	local function fitBar()
		local width = buttons.AbsoluteSize.X + restart.AbsoluteSize.X + 19
		if hasChoices or back.Visible then
			width += back.AbsoluteSize.X + 6
		end
		local wrap = restart.Visible and width > parent.AbsoluteSize.X
		local height = if wrap then 80 else 40
		controls.Position = UDim2.new(1, -6, 0, height - 40)
		bar.Size = UDim2.new(1, 0, 0, height)
		scroll.Position = px(0, height + 1)
		scroll.Size = UDim2.new(1, 0, 1, -height - 1)
	end
	for _, frame in { parent, buttons, back, restart } do
		frame:GetPropertyChangedSignal("AbsoluteSize"):Connect(fitBar)
	end
	fitBar()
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
	local rows: { GuiObject } = {}
	local transcript: Preview.Session? = nil
	local drawnLines, historyRows = 0, 0
	local function clearTranscript()
		UI.clear(scroll)
		table.clear(rows)
		transcript = nil
		drawnLines, historyRows = 0, 0
	end
	local function nextRow(control: GuiObject)
		table.insert(rows, control)
		control.LayoutOrder = #rows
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
				paragraph(Language.text("story"), "dim", 15, Enum.Font.BuilderSansBold)
			elseif i == 5 then
				paragraph(Language.text("variables"), "dim", 15, Enum.Font.BuilderSansBold)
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
				18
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
		local current = session
		local choices = if current
				and not current.busy
				and not current.failure
			then current.story.currentChoices
			else {}
		-- Within one playthrough, only the choices and notices below the
		-- transcript change. Keep the laid-out lines and their scroll extent.
		if current and current == transcript and not inspecting then
			for i = #rows, historyRows + 1, -1 do
				rows[i]:Destroy()
				rows[i] = nil
			end
		else
			clearTranscript()
		end
		playing.Visible = not inspecting
		inspected.Visible = inspecting
		UI.paint(play, "TextColor3", if inspecting then "muted" else "accent")
		UI.paint(state, "TextColor3", if inspecting then "accent" else "muted")
		back.Visible = current ~= nil and #current.path > 0
		restart.Visible = current ~= nil
		hasChoices = #choices > 0
		fitBar()
		if not current then
			paragraph(empty, "muted", 17)
			return
		end
		if current.busy then
			paragraph(Language.text("playing"), "muted", 17)
			return
		end
		if inspecting and not current.failure then
			inspect(current)
		else
			transcript = current
			for i = drawnLines + 1, #current.lines do
				local line = current.lines[i]
				local choice = string.sub(line.text, 1, #"›") == "›"
				local color = if choice then "accent" else "text"
				local size = if choice then 17 else 19
				if #line.tags > 0 then
					nextRow(TaggedLine(scroll, line.text, line.tags, color, size))
				elseif line.text ~= "" then
					paragraph(line.text, color, size)
				end
			end
			drawnLines, historyRows = #current.lines, #rows
			for _, warning in current.warnings do
				paragraph(warning, "warning", 16)
			end
			if current.failure then
				paragraph(current.failure, "error", 16)
			elseif hasChoices then
				paragraph(Language.text("choices"), "dim", 15, Enum.Font.BuilderSansBold)
				for _, choice in choices do
					local tags = choice.tags
					local hasTags = tags and #tags > 0
					local button = UI.button(
						scroll,
						"Choice" .. choice.index,
						if hasTags then "" else choice.text,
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
					if hasTags then
						TaggedLine(button, choice.text, tags, "accent", 17)
					end
					nextRow(button)
					button.Activated:Connect(function()
						if button.Parent ~= scroll or session ~= current or current.busy then
							return
						end
						Preview.choose(current, choice.index)
						Preview.tick(current)
						if not current.busy then
							render()
							return
						end
						-- Longer branches finish on heartbeat. Leave the transcript in
						-- place and prevent another click while the story advances.
						for i = historyRows + 1, #rows do
							local row = rows[i]
							if row:IsA("TextButton") then
								row.Interactable = false
							end
						end
					end)
				end
			else
				paragraph(Language.text("endOfStory"), "muted", 16)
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
		if not inspecting then
			return
		end
		inspecting = false
		render()
	end)
	state.Activated:Connect(function()
		if inspecting then
			return
		end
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
		reset = function()
			session = nil
			lastPath = {}
			clearTranscript()
			inspecting = false
			scroll.CanvasPosition = Vector2.zero
		end,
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
