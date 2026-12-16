---
title: Erste Geschichte
description: Kompiliere eine Geschichte, gib ihre Zeilen aus und triff eine Auswahl.
sidebar:
  order: 3
---

Dieses Programm kompiliert eine Geschichte und spielt sie bis zum Ende ab. Es wählt immer die erste Möglichkeit.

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

-- Löst einen Fehler aus, wenn der Quelltext ungültig ist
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

Die Ausgabe ist:

```
The ferry is here. A ticket is 3 coins.

1	Buy a ticket
2	Wait
You have 2 coins left.
```

Jede Geschichte wird mit dieser Schleife abgespielt:

1. Solange [`canContinue`](../../reference/story/#cancontinue) true ist, gibt [`Continue`](../../reference/story/#continue) die nächste Zeile zurück, die mit einem Zeilenumbruch endet.
2. Danach enthält [`currentChoices`](../../reference/story/#currentchoices) die Auswahlmöglichkeiten des Spielers. Gibt es keine, ist die Geschichte zu Ende.
3. [`ChooseChoiceIndex`](../../reference/story/#choosechoiceindex) trifft eine Auswahl, und die Geschichte kann weitergehen.

## Einmal kompilieren

Ein Spiel enthält in der Regel die kompilierte Geschichte und nicht ihren Quelltext. `story:ToJson()` gibt sie zurück, und der [Befehl `compile`](../../guides/command-line/) schreibt sie in eine Datei:

```luau
local story = ink.Story.new(json)
```

Als Nächstes erfährst du, wie du [eine Geschichte mit einem Spiel verbindest](../../guides/game/) oder wie du in einem [Roblox-Spiel](../../roblox/games/) für jeden Spieler eine Geschichte ausführst.
