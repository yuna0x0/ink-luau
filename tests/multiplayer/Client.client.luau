--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
See LICENSE in the root of the source tree.
]]

local LocalizationService = game:GetService("LocalizationService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local InkRoblox = ReplicatedStorage:WaitForChild("InkRoblox")
local Client = require(InkRoblox.Client)
local DialogueView = require(InkRoblox.DialogueView)
local Localisation = require(InkRoblox.Localisation)

local player = Players.LocalPlayer
local turns: { Client.Turn } = {}
local stops = 0
local client = Client.new({
	onTurn = function(turn)
		table.insert(turns, turn)
	end,
	onStop = function()
		stops += 1
	end,
})

local tests: { [string]: ((string, boolean) -> ()) -> () } = {}

tests.attack = function(check)
	local remote = InkRoblox:WaitForChild("Conversation") :: RemoteEvent
	local id = turns[1].id
	for _, index in { 0, -1, 4, 1.5, 0 / 0, math.huge, "1", {}, true, workspace } :: { any } do
		remote:FireServer(id, index)
		task.wait(0.25)
	end
	for _, turn in { id + 1, id - 1, 0 / 0, "1", {}, player } :: { any } do
		remote:FireServer(turn, 1)
		task.wait(0.25)
	end
	remote:FireServer()
	remote:FireServer(nil, 1)
	for _ = 1, 300 do
		remote:FireServer(id + 1, 1, string.rep("x", 100))
	end
	check("gets one turn", #turns == 1)
end

tests.pay = function(check)
	local remote = InkRoblox:WaitForChild("Conversation") :: RemoteEvent
	local id = turns[1].id
	remote:FireServer(id, 1)
	remote:FireServer(id, 1)
	remote:FireServer(id, 1)
	local deadline = os.clock() + 10
	while #turns < 2 and os.clock() < deadline do
		task.wait()
	end
	check("gets the next turn", #turns == 2 and turns[2].lines[1].text == "Paid 1.")
end

tests["only own text"] = function(check)
	check("gets only its own turn", #turns == 1)
	check("gets its own name", turns[1].lines[1].text == `Hello {player.Name}.`)
	check("gets tags", turns[1].lines[1].tags[1] == "speaker: Tester")
end

tests.view = function(check)
	local closed = false
	local shown: { string } = {}
	local typed = ""
	local view = DialogueView.new({
		parent = player:WaitForChild("PlayerGui"),
		onChoose = function(index)
			client:Choose(index)
		end,
		onClose = function()
			closed = true
		end,
		onLine = function(line)
			table.insert(shown, line.text)
		end,
		onType = function(_, character)
			typed ..= character
		end,
		translate = function(item)
			local french = LocalizationService:WaitForChild("Story") :: LocalizationTable
			return Localisation.translate(french:GetTranslator("fr"), item)
		end,
		translateSpeaker = function(speaker)
			return if speaker == "Tester" then "Testeur" else speaker
		end,
	})
	local gui = player.PlayerGui:FindFirstChild("InkDialogue") :: any
	check("starts hidden", not gui.Enabled and not view:IsOpen())
	view:Show(turns[1])
	check(
		"translates only the displayed speaker name",
		gui.Box.Plate.Speaker.Text == "Testeur"
			and not gui.Box.Plate.Speaker.AutoLocalize
			and turns[1].lines[1].tags[1] == "speaker: Tester"
	)
	check(
		"translates the line once",
		not gui.AutoLocalize
			and not gui.Box.Body.Line.AutoLocalize
			and gui.Box.Body.Line.Text == `Bonjour {player.Name}.`
	)
	check(
		"types the line",
		gui.Box.Body.Line.MaxVisibleGraphemes == 0 and view:IsTyping() and view:IsOpen()
	)
	view:Next()
	check("completes the line", gui.Box.Body.Line.MaxVisibleGraphemes == -1 and not view:IsTyping())
	check("reports no characters of a completed line", typed == "")
	check("waits before the choices", not gui.Choices.Visible)
	task.wait(0.1)
	check("shows the ▼ after a complete line", gui.Box.Mark.Visible)
	view:Choose(1)
	view:Next()
	check("shows a line without a translation", gui.Box.Body.Line.Text == "Second line.")
	task.wait(1)
	check(`reports each character ({typed})`, typed == "Second line.")
	check("shows the choices after the last line", gui.Choices.Visible)
	local box, choices = gui.Box, gui.Choices
	local last = choices.Choice3
	check(
		"the choices are above the box",
		choices.AbsolutePosition.Y >= 0
			and choices.AbsolutePosition.Y + choices.AbsoluteSize.Y <= box.AbsolutePosition.Y
	)
	check(
		"all choices can be reached",
		last.AbsolutePosition.Y + last.AbsoluteSize.Y
				<= choices.AbsolutePosition.Y + choices.AbsoluteSize.Y + 1
			or choices.ScrollingEnabled
	)
	check(
		"no scroll bar without a need",
		choices.ScrollingEnabled or choices.ScrollBarImageTransparency == 1
	)
	check("no ▼ during the choices", not box.Mark.Visible)
	local textPixels = box.Body.Line.TextSize * box.UIScale.Scale
	check(`the text is large enough ({textPixels})`, textPixels >= 21.9)
	local height = last.AbsoluteSize.Y
	check(`a choice has the size of a finger ({height})`, height >= 43.5 and height < 80)
	check(
		"translates a choice once",
		not gui.Choices.Choice1.AutoLocalize and gui.Choices.Choice1.Text == "Payer"
	)
	check("falls back for a choice", gui.Choices.Choice2.Text == "Loop")
	check("reports each line", #shown == 2)
	view:Show({ id = 0, lines = { { text = "Bye.", tags = {} } }, choices = {} })
	view:Next()
	view:Next()
	check("closes after the last line", closed and not view:IsOpen() and not view:IsChoosing())
	task.wait(0.5)
	check("is hidden again", not gui.Enabled)
	local many = {}
	for index = 1, 30 do
		table.insert(many, { index = index, text = `Choice {index}`, tags = {} })
	end
	view:Show({ id = 0, lines = {}, choices = many })
	check("offers choices", view:IsChoosing() and not view:IsTyping())
	task.wait(0.5)
	check(
		"a long list scrolls",
		choices.ScrollingEnabled
			and choices.ScrollBarThickness > 0
			and choices.AbsolutePosition.Y >= 0
			and choices.AbsoluteCanvasSize.Y > choices.AbsoluteWindowSize.Y
	)
	view:Show(turns[1])
	view:Next()
	view:Next()
	view:Next()
	view:Choose(1)
	check("waits for another turn", view:IsOpen() and not view:IsChoosing())
	view:Destroy()
	check(
		"resets view after destroy",
		not view:IsOpen() and not view:IsChoosing() and not view:IsTyping()
	)
	check("is gone", player.PlayerGui:FindFirstChild("InkDialogue") == nil)

	-- The translator of the player needs the key as well.
	local translator = Localisation.getTranslator()
	local locale = LocalizationService.RobloxLocaleId
	check(`uses the Studio locale ({locale})`, translator.LocaleId == locale)
	local item = { text = "source", tags = { "loc: test.hello", "arg name: Ada" } }
	local text = Localisation.translate(translator, item)
	local language = string.lower(locale:sub(1, 2))
	local expected = if language == "fr"
		then "Bonjour Ada."
		elseif language == "en" then "Hello Ada."
		else item.text
	check(`translates for the player ({text})`, text == expected)
	check("falls back without a translator", Localisation.translate(nil, item) == "source")
	item.tags = { "loc: missing" }
	check("falls back without an entry", Localisation.translate(translator, item) == "source")
end

tests.loop = function(_)
	client:Choose(2)
end

tests.closed = function(check)
	task.wait(0.5)
	check("is told that the conversation ended", stops == 1)
end

local report = ReplicatedStorage:WaitForChild("InkTest") :: RemoteFunction
report.OnClientInvoke = function(what: string)
	local passed = 0
	local failures = {}
	-- With deferred signals this can run before the event of the first turn.
	local deadline = os.clock() + 5
	while #turns == 0 and os.clock() < deadline do
		task.wait()
	end
	local ok, problem = pcall(tests[what], function(name: string, result: boolean)
		if result then
			passed += 1
		else
			table.insert(failures, `{what}: {name}`)
		end
	end)
	if not ok then
		table.insert(failures, `{what}: {problem}`)
	end
	return { passed = passed, failures = failures }
end
