---
title: Einführung
description: Was ink und ink-luau sind und was du für dein Projekt brauchst.
sidebar:
  order: 1
---

[ink](https://www.inklestudios.com/ink/) ist eine Skriptsprache von inkle für Geschichten mit Auswahlmöglichkeiten. Eine Geschichte ist eine Textdatei, die auch ihre Verzweigungen, ihre Variablen und ihre Logik enthält:

```ink
The last ferry of the day waits at the pier.
* [Go aboard] You step onto the deck.
* [Wait] The ferry leaves without you.
- -> END
```

ink-luau ist eine von der Community erstellte Portierung des Compilers und der Runtime von ink nach Luau. Das Spiel fragt die Geschichte nach der nächsten Zeile und den aktuellen Auswahlmöglichkeiten und entscheidet, wie es sie anzeigt.

## Was du verwendest

| Du möchtest | Verwende |
| --- | --- |
| Eine Geschichte in einem beliebigen Luau-Programm abspielen | Das [ink-Modul](../../guides/play/) |
| Geschichten in Roblox Studio schreiben | Das [Studio-Plugin](../../roblox/studio-plugin/) |
| Gespräche in einem Roblox-Spiel ausführen | [InkRoblox](../../roblox/games/), das das ink-Modul enthält |
| Das Spiel in TypeScript schreiben | Das [npm-Paket](../../roblox/roblox-ts/) |
| Geschichten auf der Kommandozeile kompilieren | Die [Lune-Befehle](../../guides/command-line/) |

## Kompatibilität

- Die Portierung folgt ink 1.2.1 plus einem Commit ([`4011b8c`](https://github.com/inkle/ink/commit/4011b8c0a01828c61dd2331613c1038a3a5f294b)).
- Geschichten, die mit inklecate oder Inky kompiliert wurden, können geladen werden, wenn ihr Format die Version 18 bis 21 hat.
- Spielstände verwenden das Format der offiziellen Runtime, Version 10.
- Das ink-Modul verwendet nur die Standardbibliothek von Luau. Es wird in Roblox Studio, in Lune und mit der Luau-Kommandozeile getestet.

## Nächste Schritte

- [Installiere](../installation/) die Bibliothek und [erstelle dann eine erste Geschichte](../first-story/).
- Du kennst ink noch nicht? Mach den [Rundgang durch ink](../tour/) oder öffne den [Playground](../../playground/).
