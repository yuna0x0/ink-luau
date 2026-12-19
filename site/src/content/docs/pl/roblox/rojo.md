---
title: Rojo i inne edytory
description: Trzymaj pliki ink na dysku, edytuj je w innym edytorze i buduj je w miejscu za pomocą Rojo.
sidebar:
  order: 6
---
Projekt edytora to folder w `ServerStorage > InkStories`. Projekt [Rojo](https://rojo.space) może zbudować ten sam folder z plików, dzięki czemu możesz pisać historię w innym edytorze.

## Pliki

```text
default.project.json
main.ink.json
story/main.ink
story/chapter.ink
```

Trzymaj pliki ink jednej historii w jednym folderze. `INCLUDE chapter.ink` znajduje plik po jego nazwie.

Zapisuj pliki w UTF-8. Końce wierszy mogą być LF lub CRLF, a znacznik kolejności bajtów (BOM) na początku jest akceptowany. Rojo odrzuca plik tekstowy w innym kodowaniu.

## Plik projektu

```json
{
	"name": "story",
	"syncRules": [
		{ "pattern": "*.ink", "use": "text", "suffix": "" },
		{ "pattern": "*.ink.json", "use": "text", "suffix": ".ink.json" }
	],
	"tree": {
		"$className": "DataModel",
		"ServerStorage": {
			"InkStories": {
				"$className": "Folder",
				"$attributes": { "InkStoriesRoot": true },
				"Story": {
					"$className": "Folder",
					"$attributes": { "InkProject": true, "InkProjectVersion": 1, "InkMain": "main.ink" },
					"Sources": { "$path": "story" },
					"Compiled": { "$path": "main.ink.json" }
				}
			}
		}
	}
}
```

- `"suffix": ""` zachowuje `.ink` w nazwie każdego pliku. Bez tego Rojo nazywa obiekty `main` i `chapter`, a edytor nie może otworzyć projektu.
- `InkMain` to nazwa pliku głównego.
- `Compiled` to historia, którą uruchamia gra. Bez tego wpisu miejsce zawiera tylko pliki ink: otwórz projekt w edytorze i wybierz **Zapisz projekt w miejscu**, aby zbudować historię.

## Budowanie

```sh
ink-luau compile -o main.ink.json story/main.ink
rojo build -o game.rbxl
```

Pierwsze polecenie jest opisane na stronie [Wiersz poleceń](../../guides/command-line/). Po zmianie plików uruchom oba ponownie.

Historia zapisana z edytora w Studio zmienia miejsce, a nie pliki.

## Synchronizacja na żywo

```sh
rojo serve
```

Połącz wtyczkę Rojo w Studio. Zmiana zapisana w pliku trafia do miejsca, a projekt otwarty w edytorze podąża za nią. Tekst, którego nie zapisano w edytorze, pozostaje. Jeśli ten sam plik zmienił się w edytorze i na dysku, edytor zachowuje twój tekst jako lokalną wersję roboczą.

Gdy projekt jest otwarty, edytor zapisuje też nową wersję w `Compiled` po takiej zmianie, jako jeden krok, który Studio może cofnąć. Wersja powstaje z zapisanych plików. Niezapisany tekst w edytorze nie jest jej częścią. Pliki, które się nie kompilują, pozostawiają zapisaną wersję bez zmian. Aby to wyłączyć, odznacz **Przebuduj po zmianach z zewnątrz** w ustawieniach edytora.

Stan **Zapisano. Gra używa poprzedniej wersji.** oznacza, że `Compiled` jest starszy niż pliki ink. Uruchom ponownie polecenie kompilacji. Jeśli plik projektu nie ma wpisu `Compiled`, wybierz **Zapisz projekt w miejscu**.

Gdy Rojo się łączy, zapisuje pliki w miejsce tego, co zapisał edytor. Zmiany, które chcesz zachować, wprowadzaj w plikach. Dotyczy to także `Compiled`, gdy plik projektu ma dla niego wpis.
