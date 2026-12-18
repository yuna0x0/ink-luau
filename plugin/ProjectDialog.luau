--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
See LICENSE in the root of the source tree.
]]

local Controls = require(script.Parent.Controls)
local Language = require(script.Parent.core.Language)
local UI = require(script.Parent.UI)
local px = UDim2.fromOffset

export type Request = {
	title: string,
	body: string?,
	warning: string?,
	confirm: string,
	danger: boolean?,
	choices: { string }?,
	initial: string?,
	extension: string?,
	alternative: { label: string, request: Request }?,
	secondary: { label: string, action: () -> () }?,
	closed: (() -> ())?,
	submit: (string?) -> (string | Request)?,
}

-- Projects and files share the same naming, confirmation and validation UI.
return function(root: Frame)
	local shield, panel, title = Controls.dialog(root, "Confirm", "", 440, false)
	local body = UI.text(panel, "Body", "", UDim2.new(), UDim2.new(), "muted")
	local hint = UI.text(panel, "Hint", "", UDim2.new(), UDim2.new(), "warning")
	hint.RichText = true
	local field = Controls.field(panel, "projectName", UDim2.new(), UDim2.new())
	local suffix = UI.text(panel, "Extension", "", UDim2.new(), px(48, 34), "muted")
	local issue = UI.text(panel, "Error", "", UDim2.new(), UDim2.new(), "error")
	local list = UI.scroll(panel, "Choices", UDim2.new(), UDim2.new())
	list.ScrollingDirection = Enum.ScrollingDirection.Y
	local answers = UI.row(panel, "Answers", UDim2.new(0, 18, 1, -48), UDim2.new(1, -36, 0, 32), 8)
	local alternative = UI.fit(answers, "Alternative", "", 32, "flat")
	UI.fill(UI.make("Frame", answers, { Name = "Space" }))
	local cancel = UI.fit(answers, "Cancel", Language.text("cancel"), 32, "flat")
	local accept = UI.fit(answers, "Accept", "", 32, "primary")
	local remove = UI.fit(answers, "Delete", "", 32, "danger")
	local pending: Request? = nil
	local selected: string? = nil
	local busy = false
	local confirm = accept
	local width = 440
	Controls.truncated(root, title, title)
	Controls.truncated(root, body, body)
	Controls.truncated(root, issue, issue)
	Controls.truncated(root, hint, hint)

	local function layout()
		local content = width - 36
		local y = Controls.wrap(title, 18, 14, content, 70)
		if body.Text ~= "" then
			-- Keep the recovery path and validation visible even for a long project name.
			local limit = if pending and pending.secondary
				then 152
				elseif alternative.Visible then 116
				elseif field.Visible and hint.Visible then body.TextSize * 2 + 4
				else 84
			y = Controls.wrap(body, 18, y + 6, content, limit)
		else
			body.Visible = false
		end
		if hint.Visible then
			-- Reserve space for validation and actions at the minimum widget height.
			local limit = if issue.Text == "" then 280 else 228
			y = Controls.wrap(
				hint,
				18,
				y + 6,
				content,
				math.max(hint.TextSize + 4, limit - y - (if field.Visible then 46 else 0))
			)
		end
		if field.Visible then
			y += 12
			local inputWidth = content - (if suffix.Visible then 54 else 0)
			field.Position = px(18, y)
			field.Size = px(inputWidth, 34)
			suffix.Position = px(18 + inputWidth + 8, y)
			y += 34
		end
		if issue.Text ~= "" then
			y = Controls.wrap(issue, 18, y + 6, content, math.min(70, 264 - y))
		else
			issue.Visible = false
		end
		if list.Visible then
			y += 10
			local height = math.min(list.CanvasSize.Y.Offset, 136, math.max(34, 270 - y))
			list.Position = px(18, y)
			list.Size = px(content, height)
			y += height
		end
		panel.Size = px(width, y + 64)
	end

	local function allowed(): boolean
		return pending ~= nil
			and (not list.Visible or selected ~= nil)
			and (not field.Visible or string.find(field.Text, "%S") ~= nil)
	end
	local function enable()
		confirm.Interactable = allowed() and not busy
		confirm.TextTransparency = if confirm.Interactable then 0 else 0.5
	end
	local function close()
		if busy then
			return
		end
		local closed = pending and pending.closed
		pending, selected = nil, nil
		shield.Visible = false
		UI.clear(list)
		if closed then
			closed()
		end
	end
	local show: (Request) -> ()
	local function submit()
		local request = pending
		if not request or busy or not allowed() then
			return
		end
		busy = true
		enable()
		local ok, problem = pcall(request.submit, if field.Visible then field.Text else selected)
		busy = false
		if ok and type(problem) == "table" then
			close()
			show(problem)
		elseif not ok or problem then
			Controls.message(issue, tostring(problem))
			enable()
			layout()
			if field.Visible then
				field:CaptureFocus()
			end
		else
			close()
		end
	end
	cancel.Activated:Connect(close)
	alternative.Activated:Connect(function()
		local secondary = pending and pending.secondary
		if secondary and not busy then
			close()
			task.defer(secondary.action)
			return
		end
		local nextStep = pending and pending.alternative
		if nextStep and not busy then
			close()
			show(nextStep.request)
		end
	end)
	for _, button in { accept, remove } do
		button.Activated:Connect(function()
			if button == confirm then
				submit()
			end
		end)
	end
	field:GetPropertyChangedSignal("Text"):Connect(function()
		if not pending then
			return
		end
		if issue.Text ~= "" then
			issue.Text = ""
			layout()
		end
		enable()
	end)
	field.FocusLost:Connect(function(enter, input)
		if not field.Visible then
			return
		end
		if enter then
			submit()
		elseif input and input.KeyCode == Enum.KeyCode.Escape then
			close()
		end
	end)
	function show(request: Request)
		if pending then
			return
		end
		pending = request
		alternative.Visible = request.alternative ~= nil or request.secondary ~= nil
		alternative.Text = if request.alternative
			then request.alternative.label
			elseif request.secondary then request.secondary.label
			else ""
		width = if request.alternative or request.secondary
			then 592
			elseif request.body or request.choices or request.danger or request.warning then 520
			else 440
		title.Text, issue.Text = request.title, ""
		Controls.message(body, request.body or "")
		hint.Text = request.warning or ""
		hint.Visible = hint.Text ~= ""
		remove.Visible = request.danger == true
		accept.Visible = not remove.Visible
		confirm = if remove.Visible then remove else accept
		confirm.Text = request.confirm
		local choices = request.choices
		list.Visible = choices ~= nil
		field.Visible = request.initial ~= nil
		suffix.Visible = request.extension ~= nil
		suffix.Text = request.extension or ""
		field.PlaceholderText = Language.text(if suffix.Visible then "fileName" else "projectName")
		field.Text = request.initial or ""
		selected = nil
		if choices then
			Controls.entryList(
				root,
				list,
				choices,
				if #choices == 1 then choices[1] else nil,
				function(name)
					selected = name
					enable()
				end
			)
		else
			enable()
		end
		layout()
		shield.Visible = true
		if field.Visible then
			field:CaptureFocus()
			field.CursorPosition = #field.Text + 1
			field.SelectionStart = 1
		end
	end
	return {
		show = show,
		dismiss = close,
		visible = function()
			return shield.Visible
		end,
	}
end
