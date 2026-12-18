--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
See LICENSE in the root of the source tree.
]]

-- The texts of the plugin in the language of Studio. Messages of the compiler
-- and terms such as knot or divert stay as ink writes them.

type Texts = { [string]: string }

local English: Texts = require("./languages/en") :: any

local Language = {}

Language.all = {
	de = require("./languages/de"),
	en = English,
	es = require("./languages/es"),
	fr = require("./languages/fr"),
	id = require("./languages/id"),
	it = require("./languages/it"),
	ja = require("./languages/ja"),
	ko = require("./languages/ko"),
	pl = require("./languages/pl"),
	["pt-br"] = require("./languages/pt-br"),
	th = require("./languages/th"),
	tr = require("./languages/tr"),
	vi = require("./languages/vi"),
	["zh-cn"] = require("./languages/zh-cn"),
	["zh-tw"] = require("./languages/zh-tw"),
} :: { [string]: any }

local current: Texts = English
local selected = "en"

-- The language for a locale such as `de_DE`, `pt-PT` or `zh_TW`
function Language.find(locale: string): string
	local name = string.gsub(string.lower(locale), "_", "-")
	local base = string.match(name, "^%a+") or ""
	if Language.all[name] then
		return name
	elseif base == "zh" then
		local traditional = string.find(name, "hant")
			or string.find(name, "%-hk")
			or string.find(name, "%-mo")
			or string.find(name, "%-tw")
		return if traditional then "zh-tw" else "zh-cn"
	elseif base == "pt" then
		return "pt-br"
	end
	return if Language.all[base] then base else "en"
end

function Language.use(locale: string)
	selected = Language.find(locale)
	current = Language.all[selected]
end

-- Match the tutorial screenshot to the current translation.
function Language.locale(): string
	return selected
end

-- Replaces `{name}` in a text with the value of that name.
function Language.text(key: string, values: { [string]: string | number }?): string
	local text = current[key] or English[key]
	assert(text, `Missing text '{key}'`)
	return if values then (string.gsub(text, "{(%w+)}", values :: any)) else text
end

-- A severity or the kind of a symbol. Terms of ink have no translation.
function Language.term(name: string): string
	return current[string.lower(name)] or name
end

return Language
