---
title: Wprowadzenie
description: Czym są ink i ink-luau i czego potrzebujesz w swoim projekcie.
sidebar:
  order: 1
---

[ink](https://www.inklestudios.com/ink/) to język skryptowy firmy inkle do pisania historii z wyborami. Historia jest plikiem tekstowym, który zawiera też jej rozgałęzienia, zmienne i logikę:

```ink
The last ferry of the day waits at the pier.
* [Go aboard] You step onto the deck.
* [Wait] The ferry leaves without you.
- -> END
```

ink-luau to tworzony przez społeczność port kompilatora i runtime'u ink na Luau. Gra pyta historię o następną linię oraz bieżące wybory i decyduje, jak je pokazać.

## Czego użyć

| Chcesz | Użyj |
| --- | --- |
| Odtworzyć historię w dowolnym programie Luau | [Moduł ink](../../guides/play/) |
| Pisać historie w Roblox Studio | [Wtyczka do Studio](../../roblox/studio-plugin/) |
| Prowadzić rozmowy w grze Roblox | [InkRoblox](../../roblox/games/), który zawiera moduł ink |
| Napisać grę w TypeScript | [Pakiet npm](../../roblox/roblox-ts/) |
| Kompilować historie w wierszu poleceń | [Polecenia Lune](../../guides/command-line/) |

## Zgodność

- Port odpowiada wersji ink 1.2.1 z jednym dodatkowym commitem ([`4011b8c`](https://github.com/inkle/ink/commit/4011b8c0a01828c61dd2331613c1038a3a5f294b)).
- Historie skompilowane przez inklecate lub Inky można wczytać, jeśli ich format ma wersję od 18 do 21.
- Zapisy używają formatu oficjalnego runtime'u w wersji 10.
- Moduł ink używa tylko biblioteki standardowej Luau. Jest testowany w Roblox Studio, w Lune i w wierszu poleceń Luau.

## Następne kroki

- [Zainstaluj](../installation/) bibliotekę, a potem [utwórz pierwszą historię](../first-story/).
- Nie znasz jeszcze ink? Zobacz [przegląd ink](../tour/) albo otwórz [playground](../../playground/).
