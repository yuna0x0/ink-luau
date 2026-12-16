---
title: Wtyczka do Studio
description: Pisz, podglądaj i zapisuj historie ink w Roblox Studio.
sidebar:
  order: 1
---

## Instalacja

1. Zbuduj wtyczkę poleceniem `rojo build plugin.project.json -o InkStudio.rbxm`.
2. Skopiuj `InkStudio.rbxm` do lokalnego folderu Plugins w Studio i uruchom Studio ponownie.
3. W trybie edycji otwórz **ink** na pasku narzędzi Plugins.

## Pisanie historii

- Wypróbuj przykład, kliknij **Nowa**, aby utworzyć nową historię, albo kliknij **Importuj**, aby wybrać pliki `.ink` w kodowaniu UTF-8. Zaznacz razem plik główny i wszystkie dołączane przez niego pliki. Nazwy plików muszą być niepowtarzalne we wszystkich folderach.
- Wtyczka zaczyna od `main.ink`, jeśli taki plik istnieje, a w przeciwnym razie od pierwszego pliku. Aby to zmienić, wybierz kartę i kliknij **Ustaw jako główny**.
- Karty to otwarte pliki. **×** zamyka kartę, a plik zostaje w projekcie. Przycisk listy przed kartami pokazuje wszystkie pliki projektu. Otwórz tam plik albo kliknij **Zmień nazwę** lub **Usuń**. Dwukrotne kliknięcie karty także zmienia nazwę jej pliku. Usunięty plik znika z miejsca przy zapisywaniu.
- **+** dodaje plik wraz z jego wierszem `INCLUDE` w pliku głównym. Zmiana nazwy lub usunięcie pliku zmienia też wiersze, które go dołączają. Pliku głównego nie można usunąć.
- Kliknij podpowiedź, aby ją wstawić, a komunikat na dole, aby przejść do jego wiersza. Wiersz i kolumna kursora są widoczne w dolnym rogu.

## Podgląd

Podgląd odświeża się po przerwie w pisaniu i zachowuje dotychczasowe wybory.

- **Graj** wybiera knot lub stitch, od którego zacząć.
- **Wstecz** wraca do wcześniejszego wyboru.
- **Stan** pokazuje zmienne.

Podgląd nie ma funkcji gry. Funkcja `EXTERNAL` używa swojej [funkcji zastępczej w ink](../../guides/game/#external-functions).

## Zapisywanie

Gdy historia się skompiluje, kliknij **Zapisz**, a potem zapisz miejsce w Studio. Do tego czasu zmiany są tylko w pamięci. Zaimportowane pliki się nie zmieniają.

Projekt znajduje się w Explorerze w `ServerStorage.InkStories`. Kliknij dwukrotnie jeden z jego plików, aby otworzyć go w edytorze ink. Pliki są obiektami ModuleScript bez kodu, więc Studio może zapytać, czy wtyczka może dodawać skrypty. Aby otwierać edytor klawiszem, ustaw klawisz dla **Otwórz edytor ink** w **File > Customize Shortcuts**.

## Użycie historii w grze

`Stories.read` zwraca skompilowaną historię projektu dla [`Server`](../games/) albo dla `ink.Story.new`:

```luau
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local Stories = require(ReplicatedStorage.InkRoblox.Stories)
local json = Stories.read(ServerStorage.InkStories.main)
```

## Język

Wtyczka używa języka Studio (**File > Studio Settings**, **Language**): niemieckiego, angielskiego, hiszpańskiego, francuskiego, indonezyjskiego, włoskiego, japońskiego, koreańskiego, polskiego, brazylijskiego portugalskiego, tajskiego, tureckiego, wietnamskiego oraz chińskiego uproszczonego i tradycyjnego. Przy innych językach teksty są po angielsku. Po zmianie języka uruchom Studio ponownie. Komunikaty kompilatora ink są po angielsku.
