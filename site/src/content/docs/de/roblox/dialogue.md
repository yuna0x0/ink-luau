---
title: Dialogbox
description: Zeige Züge mit DialogueView an und ergänze Sounds, Animationen und Kameras.
sidebar:
  order: 3
---

`DialogueView` zeigt die Zeilen eines Zugs nacheinander an und danach die Auswahlmöglichkeiten. Die Dialogbox funktioniert mit Maus, Touch, Tastatur und Gamepad und passt sich an Smartphones, Tablets, Computer und Fernseher an. Kopiere das Modul und ändere es passend zu deinem Spiel.

![Ein Gespräch mit einem Kapitän in einem Roblox-Spiel mit drei Auswahlmöglichkeiten](~/assets/screenshots/game.webp)

![Dasselbe Gespräch auf einem Smartphone](~/assets/screenshots/game-phone.webp)

## Sprecher

Ein Tag zeigt einen Namen über dem Text an:

```ink
The ferry leaves soon. # speaker: Captain
```

## Sounds, Animationen und die Kamera

`onLine` erhält jede Zeile mit ihren Tags, wenn sie erscheint, und `onType` jedes Zeichen:

```luau
DialogueView.new({
	parent = playerGui,
	onChoose = choose,
	onLine = function(line)
		for _, tag in line.tags do
			local name = string.match(tag, "^anim: (.*)$")
			if name then
				playAnimation(name)
			end
		end
	end,
	onType = function(line, character)
		if character ~= " " then
			typingSound:Play()
		end
	end,
})
```

`onType` wird nicht für den Rest einer Zeile aufgerufen, die der Spieler vervollständigt, und auch nicht bei reduzierter Bewegung, bei der der Text sofort erscheint.

## Ohne Server

Die Ansicht hängt nicht von `Server` und `Client` ab. Eine Geschichte, die auf dem Client läuft, kann ihre Zeilen mit derselben Form eines Zugs anzeigen:

```luau
view:Show({
	id = 1,
	lines = { { text = "Hello!", tags = { "speaker: Captain" } } },
	choices = { { index = 1, text = "Hi.", tags = {} } },
})
```

Führe eine Geschichte nur dann auf dem Client aus, wenn sie keine dauerhaften Auswirkungen hat, denn Spieler können verändern, was ihr Client tut.

Alle Optionen und Methoden stehen in der [API-Referenz](../../reference/dialogue-view/).
