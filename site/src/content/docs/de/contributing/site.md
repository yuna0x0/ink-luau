---
title: Diese Website
description: Arbeite an der Dokumentation und am Playground.
sidebar:
  order: 5
---

Die Website ist mit [Astro](https://astro.build) und [Starlight](https://starlight.astro.build) erstellt. Sie benötigt Node 22.12 oder neuer und [pnpm](https://pnpm.io).

```sh
cd site
pnpm install
pnpm dev
```

| Befehl | Zweck |
| --- | --- |
| `pnpm dev` | Führt die Website auf deinem Computer aus und übernimmt Änderungen an den Seiten |
| `pnpm build` | Schreibt die Website nach `site/dist` |
| `pnpm test` | Führt die Engine des Playgrounds aus und prüft die Übersetzungen und die Links der gebauten Website |
| `pnpm run deploy` | Baut, testet und veröffentlicht die Website. Für Maintainer, nach `pnpm wrangler login` |

## Seiten

- Die Anleitungen liegen in `site/src/content/docs`.
- Die Seiten in `reference` schreibt `tools/reference.mjs` aus den Typen und Kommentaren in `modules/ink/src`, `modules/roblox/src` und `modules/ink/index.d.ts`. Ändere den Kommentar dort, nicht die Seite. Führe `pnpm prepare-files` aus, um sie neu zu schreiben.
- Verlinke andere Seiten mit relativen Adressen, zum Beispiel `../../guides/play/`.

## Übersetzungen

Die Website gibt es in den Sprachen von Roblox Studio. Die API-Referenz gibt es nur auf Englisch.

- Die Seiten liegen in einem Ordner pro Sprache, zum Beispiel `site/src/content/docs/ja`. Eine Seite ohne Übersetzung wird auf Englisch angezeigt.
- Die Texte der Kopfzeile, der Fußzeile und des Playgrounds liegen in `site/src/content/i18n`.
- Die Geschichten des Playgrounds liegen in `site/src/playground/examples`.
- Begriffe von ink, zum Beispiel Knot und Divert, bleiben auf Englisch. Der Code ist in allen Sprachen gleich, mit Ausnahme seiner Kommentare.
- Wenn du eine englische Seite änderst, ändere auch ihre Übersetzungen. `node tools/translations.mjs ja` vergleicht die Überschriften, den Code, die Links und die Listen einer Sprache mit den englischen Seiten.

Die Übersetzungen wurden mit KI erstellt und nicht von Muttersprachlern geprüft. Korrekturen sind willkommen.

## Playground

`tools/engine.mjs` fügt die Module von `modules/ink/src` mit dem offiziellen Web-Build von Luau zu einem Skript zusammen. Der Web-Build wird einmal heruntergeladen und anhand einer Prüfsumme geprüft. Ein Worker im Browser kompiliert die Geschichte damit, spielt sie ab und wiederholt nach jeder Änderung die getroffene Auswahl.
