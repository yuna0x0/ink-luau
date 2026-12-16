---
title: Plugin per Studio
description: Scrivi, visualizza in anteprima e salva storie ink in Roblox Studio.
sidebar:
  order: 1
---

## Installare

1. Crea il plugin con `rojo build plugin.project.json -o InkStudio.rbxm`.
2. Copia `InkStudio.rbxm` nella cartella Plugins locale di Studio e riavvia Studio.
3. In modalità di modifica, apri **ink** nella barra degli strumenti Plugins.

## Scrivere una storia

- Prova l'esempio, fai clic su **Nuovo** per creare una storia, oppure su **Importa** per selezionare file `.ink` in UTF-8. Seleziona insieme il file principale e tutti i file che include. I nomi dei file devono essere univoci, anche tra cartelle diverse.
- Il plugin parte da `main.ink` se esiste, altrimenti dal primo file. Per cambiare il file principale, seleziona una scheda e fai clic su **Rendi principale**.
- Le schede sono i file aperti. **×** chiude una scheda, e il file resta nel progetto. Il pulsante dell'elenco prima delle schede mostra tutti i file del progetto. Apri lì un file, oppure fai clic su **Rinomina** o **Elimina**. Anche un doppio clic su una scheda rinomina il suo file. Un file eliminato scompare dal place quando salvi.
- **+** aggiunge un file, con la sua riga `INCLUDE` nel file principale. Rinominare o eliminare un file cambia anche le righe che lo includono. Il file principale non può essere eliminato.
- Fai clic su un suggerimento per inserirlo, e su un messaggio in basso per passare alla sua riga. La riga e la colonna del cursore sono nell'angolo in basso.

## Anteprima

L'anteprima si aggiorna dopo una pausa nella digitazione e mantiene le scelte fatte fino a quel momento.

- **Gioca** permette di scegliere un knot o uno stitch da cui iniziare.
- **Indietro** torna a una scelta precedente.
- **Stato** mostra le variabili.

L'anteprima non ha le funzioni del gioco. Una funzione `EXTERNAL` usa il suo [fallback in ink](../../guides/game/#external-functions).

## Salvare

Fai clic su **Salva** quando la storia è stata compilata, poi salva il place in Studio. Fino ad allora le modifiche sono solo in memoria. I file che hai importato non cambiano.

Il progetto è nell'Explorer, sotto `ServerStorage.InkStories`. Fai doppio clic su uno dei suoi file per aprirlo nell'editor ink. I file sono ModuleScript senza codice, quindi Studio può chiederti di consentire al plugin di aggiungere script. Per aprire l'editor con un tasto, assegnane uno ad **Apri l'editor ink** in **File > Customize Shortcuts**.

## Usare la storia in un gioco

`Stories.read` restituisce la storia compilata di un progetto, per [`Server`](../games/) o per `ink.Story.new`:

```luau
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local Stories = require(ReplicatedStorage.InkRoblox.Stories)
local json = Stories.read(ServerStorage.InkStories.main)
```

## Lingua

Il plugin usa la lingua di Studio (**File > Studio Settings**, **Language**): tedesco, inglese, spagnolo, francese, indonesiano, italiano, giapponese, coreano, polacco, portoghese brasiliano, thailandese, turco, vietnamita, cinese semplificato e cinese tradizionale. Con le altre lingue è in inglese. Riavvia Studio dopo un cambio di lingua. I messaggi del compilatore ink sono in inglese.
