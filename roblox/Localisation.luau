--!strict

-- Translates lines and choices with Roblox localisation tables. The tags belong
-- to the line or choice:
--
--   You have {n} tickets. # loc: ferry.tickets # arg n: {n}
--
-- `loc` is the key in the table. Each `arg` fills in a `{name}` of the
-- translation. Without a key or a translation, the text of the story is used.

local LocalizationService = game:GetService("LocalizationService")
local Players = game:GetService("Players")

local Tags = require(script.Parent.core.Tags)

export type Item = { text: string, tags: { string } }

local Localisation = {}

-- The translator for the language of the local player. Yields until the tables
-- of the game are loaded. A place that is not published has only the tables in
-- the place, and Roblox then offers no replacement for the deprecated call.
function Localisation.getTranslator(): Translator
	local player = Players.LocalPlayer
	local ok, translator = pcall(function()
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
