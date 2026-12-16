---
title: Introduzione
description: Che cosa sono ink e ink-luau, e che cosa serve per il tuo progetto.
sidebar:
  order: 1
---

[ink](https://www.inklestudios.com/ink/) è un linguaggio di scripting creato da inkle per storie con scelte. Una storia è un file di testo che contiene anche le diramazioni, le variabili e la logica:

```ink
The last ferry of the day waits at the pier.
* [Go aboard] You step onto the deck.
* [Wait] The ferry leaves without you.
- -> END
```

ink-luau è un porting in Luau, realizzato dalla community, del compilatore e del runtime di ink. Il gioco chiede alla storia la riga successiva e le scelte attuali, e decide come mostrarle.

## Che cosa usare

| Vuoi | Usa |
| --- | --- |
| Eseguire una storia in un qualsiasi programma Luau | Il [modulo ink](../../guides/play/) |
| Scrivere storie in Roblox Studio | Il [plugin per Studio](../../roblox/studio-plugin/) |
| Gestire conversazioni in un gioco Roblox | [InkRoblox](../../roblox/games/), che contiene il modulo ink |
| Scrivere il gioco in TypeScript | Il [pacchetto npm](../../roblox/roblox-ts/) |
| Compilare storie dalla riga di comando | I [comandi Lune](../../guides/command-line/) |

## Compatibilità

- Il porting segue ink 1.2.1 più un commit ([`4011b8c`](https://github.com/inkle/ink/commit/4011b8c0a01828c61dd2331613c1038a3a5f294b)).
- Le storie compilate da inklecate o Inky si possono caricare se il loro formato è una versione da 18 a 21.
- I salvataggi usano il formato del runtime ufficiale, versione 10.
- Il modulo ink usa solo la libreria standard di Luau. È testato in Roblox Studio, in Lune e con lo strumento a riga di comando di Luau.

## Passi successivi

- [Installa](../installation/) la libreria, poi [crea la prima storia](../first-story/).
- Non conosci ink? Segui la [panoramica di ink](../tour/) o apri il [playground](../../playground/).
