---
title: Kompilowanie historii
description: Kompiluj źródło ink, obsługuj błędy i dołączaj inne pliki.
sidebar:
  order: 1
---

```luau
local compiler = ink.Compiler.new(source, { sourceFilename = "ferry.ink" })
local story = assert(compiler:Compile())
local json = story:ToJson()
```

`Compile` zwraca obiekt [`Story`](../../reference/story/) gotowy do odtwarzania. `ToJson` zwraca skompilowaną historię w formacie oficjalnego kompilatora, więc mogą ją wczytać inne runtime'y ink.

Wszystkie opcje opisuje [dokumentacja API](../../reference/compiler/#compileroptions).

## Błędy i ostrzeżenia

Bez funkcji obsługi błąd w źródle jest zgłaszany jako błąd Luau. Jeśli podasz `errorHandler`, komunikaty trafiają do niego, a `Compile` po błędzie zwraca `nil`:

```luau
local compiler = ink.Compiler.new(source, {
	sourceFilename = "ferry.ink",
	errorHandler = function(message, severity)
		print(message) -- ERROR: 'ferry.ink' line 4: ...
	end,
})
```

Poziom ważności to `"Error"`, `"Warning"` albo, dla wiersza z `TODO:`, `"Author"`. Kompilator zatrzymuje się na pierwszym błędzie.

## Dołączanie innych plików

Biblioteka nie czyta plików. Aby używać `INCLUDE`, przekaż `fileHandler` z dwiema metodami:

```luau
local files = {
	["main.ink"] = "INCLUDE shop.ink\n-> shop",
	["shop.ink"] = "=== shop ===\nThe shop is closed.\n-> END",
}

local compiler = ink.Compiler.new(files["main.ink"], {
	sourceFilename = "main.ink",
	fileHandler = {
		-- Zamienia nazwę po INCLUDE na ścieżkę lub klucz
		ResolveInkFilename = function(_, name)
			return name
		end,
		LoadInkFileContents = function(_, key)
			return files[key]
		end,
	},
})
```

[Polecenie `compile`](../command-line/#compile) i [wtyczka do Studio](../../roblox/studio-plugin/) robią to za Ciebie.

## Zliczanie wszystkich odwiedzin

Skompilowana historia zlicza odwiedziny tylko tych knotów i stitchy, których liczby odwiedzin używa. Ustaw `countAllVisits = true`, jeśli gra odczytuje te liczby za pomocą [`VisitCountAtPathString`](../../reference/story-state/#visitcountatpathstring).
