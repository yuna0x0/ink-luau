---
title: Mit dem offiziellen ink vergleichen
description: Wie die Portierung gegen den Compiler und die Runtime von inkle getestet wird.
sidebar:
  order: 3
---

Die Geschichten in `tests/stories` wurden mit dem offiziellen C#-Programm kompiliert und abgespielt. Die Tests vergleichen das kompilierte JSON, den Text, die Tags, die Auswahlmöglichkeiten, die Fehler und die Spielstände dieser Portierung mit dessen Ausgabe.

## Eine Geschichte hinzufügen

1. Füge in `tests/stories/cases` einen Ordner mit einer `story.ink` hinzu, so wie die anderen.
2. Lege eine Kopie von [ink](https://github.com/inkle/ink) neben dieses Repository, auf dem Stand des Commits in `agent/knowledge/upstream.md`.
3. Erzeuge mit dem .NET 8 SDK oder neuer die erwarteten Ergebnisse neu:

   ```sh
   cd tools/reference
   dotnet build -c Release
   dotnet bin/Release/net8.0/ink-reference.dll tests ../../tests
   ```

4. Führe die Tests aus.

## Einer neuen Version von ink folgen

`agent/knowledge/upstream.md` nennt den portierten Commit und enthält die Schritte. Kurz gesagt: Lies die Änderungen an `ink-engine-runtime` und `compiler` seit diesem Commit, portiere sie, füge Geschichten für das neue Verhalten hinzu und erzeuge die Ergebnisse neu.
