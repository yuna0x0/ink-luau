---
title: Eine Geschichte mit einem Spiel verbinden
description: Rufe aus der Geschichte das Spiel auf und lies oder ändere im Spiel die Geschichte.
sidebar:
  order: 3
---

| Ziel | Verwende |
| --- | --- |
| Aus der Geschichte das Spiel aufrufen | [Externe Funktionen](#external-functions) |
| Angeben, wie eine Zeile dargestellt wird | [Tags](#tags) |
| Werte gemeinsam nutzen | [Variablen](#variables) |
| Die Geschichte etwas fragen | [Funktionen der Geschichte](#functions-of-the-story) |

## Externe Funktionen

Deklariere die Funktion in der Geschichte. Eine ink-Funktion mit demselben Namen ist ihr Fallback für Umgebungen, in denen das Spiel fehlt, zum Beispiel eine Vorschau:

```ink
EXTERNAL give(item)

* [Take the key]
	~ give("Key")
	You take the key.
- -> END

=== function give(item)
~ return
```

Binde die Luau-Funktion vor dem ersten `Continue`:

```luau
story:BindExternalFunction("give", function(item)
	table.insert(backpack, item)
end)
```

Die Funktion erhält die Argumente direkt und kann eine Zahl, einen Text, einen Wahrheitswert oder eine Liste zurückgeben. Sie sollte nicht yielden, weil sich die Geschichte mitten in einem Schritt befindet.

### Funktionen ohne Auswirkungen

Die Geschichte läuft der angezeigten Zeile etwas voraus, um festzustellen, ob der nächste Text zur selben Zeile gehört. Standardmäßig wird eine externe Funktion nicht vorzeitig aufgerufen. Übergib `true` als letztes Argument, wenn eine Funktion nur einen Wert zurückgibt. Sie kann dann früher und mehr als einmal aufgerufen werden:

```luau
story:BindExternalFunction("coins", function()
	return player.coins
end, true)
```

Verwende den Standard für alles, was das Spiel verändert.

### Fallbacks

Setze `story.allowExternalFunctionFallbacks = true`, um für alles, was nicht gebunden ist, die ink-Funktionen zu verwenden. Andernfalls meldet das erste `Continue` einen Fehler für eine fehlende Funktion.

## Tags

`currentTags` enthält die Tags der aktuellen Zeile, `choice.tags` die einer Auswahlmöglichkeit und `globalTags` die am Anfang der Geschichte. Ein Tag ist Text ohne feste Form. Üblich ist ein Name mit einem Wert:

```ink
The door opens. # sound: door # speaker: Narrator
```

```luau
for _, tag in story.currentTags do
	local key, value = string.match(tag, "^(%w+): (.*)$")
	if key == "sound" then
		playSound(value)
	end
end
```

Tags können Werte der Geschichte enthalten, zum Beispiel `# mood: {mood}`.

## Variablen

```luau
story.variablesState.health = 10
print(story.variablesState.health)

story:ObserveVariable("health", function(name, value)
	updateHealthBar(value)
end)
```

Nur Variablen, die die Geschichte mit `VAR` oder `LIST` deklariert, können gesetzt oder beobachtet werden. Ein Beobachter wird nach `Continue` einmal aufgerufen, mit dem letzten Wert.

## Funktionen der Geschichte

```luau
local result, text = story:EvaluateFunction("price", "sword")
```

Das ruft `=== function price(item)` der Geschichte auf. Der zweite Wert ist der Text, den die Funktion ausgegeben hat.

## Sicherheit

- Eine Geschichte kann nur Funktionen aufrufen, die das Spiel bindet. Die Runtime führt keinen Code aus einer Geschichte oder einem Spielstand aus und sucht keine globalen Variablen anhand ihres Namens.
- Prüfe die Argumente einer Funktion mit dauerhafter Wirkung, so wie du es bei anderen Eingaben tust.
- Führe die Geschichte in einem Mehrspieler-Spiel auf dem Server aus. Siehe [Roblox-Spiele](../../roblox/games/).
