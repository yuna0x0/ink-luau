---
title: Wiersz poleceń
description: Kompiluj historie i zbieraj teksty do tłumaczenia za pomocą Lune.
sidebar:
  order: 5
---

Repozytorium zawiera dwa polecenia dla [Lune](https://lune-org.github.io/docs). Uruchamiaj je w folderze repozytorium po wykonaniu `rokit install`.

## compile

Kompiluje plik ink do formatu JSON.

```sh
lune run tools/lune/compile ferry.ink
lune run tools/lune/compile -c -o story.json ferry.ink
```

| Opcja | Znaczenie |
| --- | --- |
| `-o PATH` | Plik wyjściowy. Domyślnie: nazwa pliku wejściowego z dodanym `.json` |
| `-c`, `--count-all-visits` | Zlicza odwiedziny wszystkich knotów, stitchy, wyborów i gatherów |

Ścieżka w `INCLUDE` jest względna wobec folderu pliku głównego i nie może prowadzić poza niego.

## strings

Zbiera teksty skompilowanej historii w tabeli do lokalizacji w Roblox.

```sh
lune run tools/lune/strings story.ink.json strings.csv
```

Po zmianie historii uruchom polecenie ponownie: zachowuje ono tłumaczenia w pliku. Zobacz [Tłumaczenia](../../roblox/translations/).
