---
title: Studio-Plugin
description: Arbeite am Plugin und an seinen Übersetzungen.
sidebar:
  order: 4
---

## Bauen

```sh
rojo build plugin.project.json -o InkStudio.rbxm
```

Kopiere die Datei in den lokalen Plugins-Ordner von Studio. Teile ohne Studio-APIs, zum Beispiel die Hervorhebung, die Vorschläge und die Vorschau, liegen in `plugin/core` und haben Tests in `tests/authoring.luau`. Prüfe den Rest von Hand in Studio, im hellen und im dunklen Theme und bei der kleinsten Fenstergröße.

## Übersetzen

Jede Sprache ist eine Datei in `plugin/core/languages` mit denselben Schlüsseln wie `en.luau`.

- Um eine Übersetzung zu korrigieren, ändere ihre Datei.
- Um eine Sprache hinzuzufügen, kopiere `en.luau`, benenne die Kopie nach der Locale und füge sie in `plugin/core/Language.luau` zu `Language.all` hinzu.
- Behalte `{name}` in einem Text bei: Ein Wert ersetzt es.
- Begriffe von ink, zum Beispiel Knot und Divert, bleiben auf Englisch.

Die Tests prüfen, dass jede Sprache alle Schlüssel und Werte hat. Die Übersetzungen wurden mit KI erstellt und nicht von Muttersprachlern geprüft. Korrekturen sind willkommen.
