---
title: Plugin per Studio
description: Lavora sul plugin e sulle sue traduzioni.
sidebar:
  order: 4
---

## Creare il plugin

```sh
rojo build plugin.project.json -o InkStudio.rbxm
```

Copia il file nella cartella Plugins locale di Studio. Le parti che non usano le API di Studio, come l'evidenziazione della sintassi, i suggerimenti e l'anteprima, sono in `plugin/core` e hanno i test in `tests/authoring.luau`. Controlla il resto a mano in Studio, con il tema chiaro e quello scuro e con la dimensione minima della finestra.

## Tradurre

Ogni lingua è un file in `plugin/core/languages` con le stesse chiavi di `en.luau`.

- Per correggere una traduzione, modifica il suo file.
- Per aggiungere una lingua, copia `en.luau`, dagli il nome del codice della lingua e aggiungila a `Language.all` in `plugin/core/Language.luau`.
- Mantieni `{name}` in un testo: viene sostituito da un valore.
- I termini di ink, come knot e divert, restano in inglese.

I test controllano che ogni lingua abbia tutte le chiavi e tutti i valori. Le traduzioni sono state fatte con l'IA e non sono state riviste da madrelingua. Le correzioni sono benvenute.
