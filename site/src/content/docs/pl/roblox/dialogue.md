---
title: Okno dialogowe
description: Pokazuj tury za pomocą DialogueView i dodawaj dźwięki, animacje i kamery.
sidebar:
  order: 3
---

`DialogueView` pokazuje linie tury jedną po drugiej, a potem jej wybory. Działa z myszą, dotykiem, klawiaturą i gamepadem oraz dopasowuje się do telefonów, tabletów, komputerów i telewizorów. Skopiuj moduł i zmień go tak, aby pasował do Twojej gry.

![Rozmowa z kapitanem w grze Roblox, z trzema wyborami](~/assets/screenshots/game.webp)

![Ta sama rozmowa na telefonie](~/assets/screenshots/game-phone.webp)

## Osoby mówiące

Tag pokazuje imię nad tekstem:

```ink
The ferry leaves soon. # speaker: Captain
```

## Dźwięki, animacje i kamera

`onLine` otrzymuje każdą linię z jej tagami w chwili, gdy się pojawia, a `onType` każdy znak:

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

`onType` nie jest wywoływane dla reszty linii, którą gracz uzupełnia od razu, ani przy ograniczonym ruchu, gdy tekst pojawia się w całości.

## Bez serwera

Widok nie zależy od modułów `Server` i `Client`. Historia działająca na kliencie może pokazywać swoje linie za pomocą tury w tej samej postaci:

```luau
view:Show({
	id = 1,
	lines = { { text = "Hello!", tags = { "speaker: Captain" } } },
	choices = { { index = 1, text = "Hi.", tags = {} } },
})
```

Uruchamiaj historię na kliencie tylko wtedy, gdy nie ma trwałych skutków, ponieważ gracze mogą zmienić działanie swojego klienta.

Wszystkie opcje i metody opisuje [dokumentacja API](../../reference/dialogue-view/).
