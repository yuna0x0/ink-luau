--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
See LICENSE in the root of the source tree.
]]

-- Translates lines and choices with Roblox localisation tables. The tags belong
-- to the line or choice:
--
--   You have {n} tickets. # loc: ferry.tickets # arg n: {n}
--
-- `loc` is the key in the table. Each `arg` fills in a `{name}` of the
-- translation. Without a key or a translation, the text of the story is used.

local LocalizationService = game:GetService("LocalizationService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Tags = require(script.Parent.core.Tags)

export type Item = { text: string, tags: { string } }

local Localisation = {}

-- A local place has no cloud table. A single embedded table can translate
-- immediately. Let Roblox resolve priority when there are several.
local function localTable(): LocalizationTable?
	local found: LocalizationTable? = nil
	for _, child in LocalizationService:GetChildren() do
		if child:IsA("LocalizationTable") then
			if found then
				return nil
			end
			found = child
		end
	end
	return found
end

-- The translator for the local player, or the Player Emulator locale in
-- Studio. May yield while Roblox loads translation tables.
function Localisation.getTranslator(): Translator
	local player = Players.LocalPlayer
	local ok, translator = pcall(function()
		if RunService:IsStudio() then
			-- Player Emulator changes RobloxLocaleId but can leave Player.LocaleId unchanged.
			local locale = LocalizationService.RobloxLocaleId
			local embedded = if game.GameId == 0 then localTable() else nil
			if embedded then
				return embedded:GetTranslator(locale)
			end
			if locale ~= player.LocaleId then
				return LocalizationService:GetTranslatorForLocaleAsync(locale)
			end
		end
		return LocalizationService:GetTranslatorForPlayerAsync(player)
	end)
	if ok then
		return translator
	end
	return (LocalizationService :: any):GetTranslatorForPlayer(player)
end

-- The translation of a line or a choice, or its own text if there is none.
function Localisation.translate(translator: Translator?, item: Item): string
	local key = Tags.find(item.tags, "loc")
	if not translator or not key then
		return item.text
	end
	local arguments: { [string]: string } = {}
	for _, tag in item.tags do
		local name, value = string.match(tag, "^%s*[Aa]rg%s+([^:]-)%s*:%s*(.-)%s*$")
		if name and value then
			arguments[name] = value
		end
	end
	-- Raises an error if there is no entry for the key.
	local ok, text = pcall(translator.FormatByKey, translator, key, arguments)
	return if ok then text else item.text
end

return Localisation
