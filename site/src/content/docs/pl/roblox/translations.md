---
title: Tłumaczenia
description: Tłumacz linie i wybory za pomocą tabel lokalizacji Roblox.
sidebar:
  order: 4
---

## Oznacz teksty

Nadaj linii lub wyborowi klucz za pomocą tagu `loc` i przekaż zmienne za pomocą `arg`:

```ink
You have {coins} coins. # loc: purse # arg coins: {coins}
* [Goodbye. # loc: bye]
```

## Zbierz teksty

[Skompiluj historię](../../guides/command-line/), a potem zapisz tabelę:

```sh
lune run tools/lune/strings story.ink.json strings.csv
```

Zmienna ma w tabeli postać `{name}`, a tłumaczenie może umieścić ją w innym miejscu zdania. Dodaj kolumnę dla każdego języka i zaimportuj plik w Studio jako `LocalizationTable`. Po zmianie historii uruchom polecenie ponownie: zachowuje ono tłumaczenia.

## Pokaż teksty

Na kliencie przekaż `translate` do [okna dialogowego](../dialogue/):

```luau
local Localisation = require(InkRoblox.Localisation)
local translator = Localisation.getTranslator()

DialogueView.new({
	parent = playerGui,
	onChoose = choose,
	translate = function(item)
		return Localisation.translate(translator, item)
	end,
})
```

`getTranslator` używa języka lokalnego gracza i czeka na wczytanie tabel. Tekst bez klucza lub tłumaczenia jest pokazywany tak, jak zapisano go w historii.
