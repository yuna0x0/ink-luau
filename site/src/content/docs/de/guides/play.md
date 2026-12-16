---
title: Eine Geschichte abspielen
description: Lies Zeilen und Auswahlmöglichkeiten, speichere den Fortschritt und halte das Spiel reaktionsfähig.
sidebar:
  order: 2
---

```luau
local story = ink.Story.new(json)

while story.canContinue do
	local line = story:Continue()
	print(line, story.currentTags)
end
for _, choice in story.currentChoices do
	print(choice.index, choice.text, choice.tags)
end
story:ChooseChoiceIndex(1)
```

Die Namen sind die der C#-Runtime. Deshalb gilt auch [Running your ink](https://github.com/inkle/ink/blob/master/Documentation/RunningYourInk.md) von inkle.

## Unterschiede zu C#

- Der Index der ersten Auswahlmöglichkeit ist 1. Spielstände behalten die Nummern von C# und funktionieren daher in beiden.
- Events wie `onError` sind Felder, die eine einzige Funktion enthalten.
- Eine ganze Luau-Zahl wird zu einem Integer in ink. Siehe [Zahlen und Listen](../values/).
- `EvaluateFunction` gibt das Ergebnis und den ausgegebenen Text zurück.

## Fehler behandeln

Setze `onError`, um die Fehler und Warnungen der Geschichte zu erhalten. Ohne `onError` löst `Continue` dafür einen Luau-Fehler aus.

```luau
story.onError = function(message, errorType)
	warn(errorType, message)
end
```

Nach einem `"Error"` hält der aktuelle Flow der Geschichte an. Nach einer `"Warning"` läuft er weiter.

## An einem Knot beginnen

`ChoosePathString` springt zu einem Knot oder einem Stitch. Weitere Argumente werden an dessen Parameter übergeben:

```luau
story:ChoosePathString("shop.counter")
story:ChoosePathString("greet", true, "Mira")
```

## Speichern und laden

`story.state` ist der Fortschritt des Spielers:

```luau
local saved = story.state:ToJson()

local story = ink.Story.new(json)
story.state:LoadJson(saved)
```

Der Spielstand enthält die Variablen, die Anzahl der Besuche, die Flows und die aktuellen Auswahlmöglichkeiten, aber nicht die Geschichte selbst. Ein ungültiger Spielstand löst einen Fehler aus und lässt den Zustand unverändert.

:::caution
Lade nur Spielstände, die aus deinem eigenen Speicher stammen. Ein Spielstand kann jede Variable der Geschichte setzen.
:::

## Die Zeit begrenzen

Eine Geschichte kann lange Berechnungen oder eine Endlosschleife enthalten. `ContinueAsync` hält nach einer Anzahl von Millisekunden an und macht beim nächsten Aufruf mit derselben Zeile weiter:

```luau
-- Einmal pro Frame
if story.canContinue then
	story:ContinueAsync(4)
	if story.asyncContinueComplete then
		print(story.currentText)
	end
end
```

`canContinue` bleibt true, bis die Zeile vollständig ist.

## Flows

Flows sind getrennte Positionen in derselben Geschichte, die sich deren Variablen teilen, zum Beispiel zwei gleichzeitige Gespräche:

```luau
story:SwitchFlow("radio")
story:ChoosePathString("radio_news")
print(story:Continue())
story:SwitchToDefaultFlow()
```
