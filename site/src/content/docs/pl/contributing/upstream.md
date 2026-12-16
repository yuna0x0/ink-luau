---
title: Porównanie z oficjalnym ink
description: Jak port jest testowany względem kompilatora i runtime'u inkle.
sidebar:
  order: 3
---

Historie w `tests/stories` zostały skompilowane i odtworzone przez oficjalny program w C#. Testy porównują skompilowany JSON, tekst, tagi, wybory, błędy i zapisy tego portu z jego wynikami.

## Dodawanie historii

1. Dodaj do `tests/stories/cases` folder z plikiem `story.ink`, taki jak pozostałe.
2. Umieść kopię [ink](https://github.com/inkle/ink) obok tego repozytorium, na commicie podanym w `agent/knowledge/upstream.md`.
3. Za pomocą .NET 8 SDK lub nowszego utwórz ponownie oczekiwane wyniki:

   ```sh
   cd tools/reference
   dotnet build -c Release
   dotnet bin/Release/net8.0/ink-reference.dll tests ../../tests
   ```

4. Uruchom testy.

## Przejście na nową wersję ink

`agent/knowledge/upstream.md` podaje przeniesiony commit i zawiera kolejne kroki. W skrócie: przeczytaj zmiany w `ink-engine-runtime` i `compiler` od tego commita, przenieś je, dodaj historie dla nowego działania i utwórz ponownie wyniki.
