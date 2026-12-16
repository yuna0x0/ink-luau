---
title: Pierwsza historia
description: Skompiluj historię, wypisz jej linie i dokonaj wyboru.
sidebar:
  order: 3
---

Ten program kompiluje historię i odtwarza ją do końca. Zawsze wybiera pierwszą możliwość.

```luau
local ink = require("./ink")

local source = [[
VAR coins = 5
The ferry is here. A ticket is 3 coins.
* [Buy a ticket]
	~ coins -= 3
	You have {coins} coins left.
* [Wait] You stay on the pier.
- -> END
]]

-- Zgłasza błąd, jeśli źródło jest nieprawidłowe
local story = assert(ink.Compiler.new(source):Compile())

while true do
	while story.canContinue do
		print(story:Continue())
	end
	if #story.currentChoices == 0 then
		break
	end
	for _, choice in story.currentChoices do
		print(choice.index, choice.text)
	end
	story:ChooseChoiceIndex(1)
end
```

Program wypisuje:

```
The ferry is here. A ticket is 3 coins.

1	Buy a ticket
2	Wait
You have 2 coins left.
```

Każda historia jest odtwarzana w takiej pętli:

1. Dopóki [`canContinue`](../../reference/story/#cancontinue) ma wartość true, [`Continue`](../../reference/story/#continue) zwraca następną linię, zakończoną znakiem nowego wiersza.
2. Potem [`currentChoices`](../../reference/story/#currentchoices) zawiera wybory gracza. Jeśli ich nie ma, historia się skończyła.
3. [`ChooseChoiceIndex`](../../reference/story/#choosechoiceindex) dokonuje wyboru i historia może toczyć się dalej.

## Skompiluj raz

Gra zwykle zawiera skompilowaną historię, a nie jej źródło. `story:ToJson()` zwraca ją, a [polecenie `compile`](../../guides/command-line/) zapisuje ją do pliku:

```luau
local story = ink.Story.new(json)
```

Następnie zobacz, jak [połączyć historię z grą](../../guides/game/) albo jak uruchomić osobną historię dla każdego gracza w [grze Roblox](../../roblox/games/).
