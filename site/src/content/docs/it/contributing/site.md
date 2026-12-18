---
title: Questo sito
description: Lavora sulla documentazione e sul playground.
sidebar:
  order: 5
---

Il sito è realizzato con [Astro](https://astro.build) e [Starlight](https://starlight.astro.build). Richiede Node 22.12 o versioni successive e [pnpm](https://pnpm.io).

```sh
cd site
pnpm install
pnpm dev
```

| Comando | Scopo |
| --- | --- |
| `pnpm dev` | Esegue il sito sul tuo computer e segue le modifiche delle pagine |
| `pnpm build` | Scrive il sito in `site/dist` |
| `pnpm test` | Esegue il motore del playground, e controlla le traduzioni e i link del sito generato |
| `pnpm run deploy` | Genera, testa e pubblica il sito. Per i maintainer, dopo `pnpm wrangler login` |

## Pagine

- Le guide sono in `site/src/content/docs`.
- Le pagine in `reference` sono scritte da `tools/reference.mjs` a partire dai tipi e dai commenti in `modules/ink/src`, `modules/roblox/src` e `modules/ink/index.d.ts`. Modifica il commento in quei file, non la pagina. Esegui `pnpm prepare-files` per riscriverle.
- Per i link ad altre pagine usa indirizzi relativi, come `../../guides/play/`.

## Traduzioni

Il sito ha le lingue di Roblox Studio. Il riferimento API è solo in inglese.

- Le pagine sono in una cartella per ogni lingua, come `site/src/content/docs/ja`. Una pagina senza traduzione viene mostrata in inglese.
- I testi dell'intestazione, del piè di pagina e del playground sono in `site/src/content/i18n`.
- Le storie del playground sono in `site/src/playground/examples`.
- I termini di ink, come knot e divert, restano in inglese. Il codice è uguale in tutte le lingue, tranne i commenti.
- Se modifichi una pagina in inglese, modifica anche le sue traduzioni. `node tools/translations.mjs ja` confronta i titoli, il codice, i link e le liste di una lingua con le pagine in inglese.

Le traduzioni sono state fatte con l'IA e non sono state riviste da madrelingua. Le correzioni sono benvenute.

## Playground

`tools/engine.mjs` unisce i moduli di `modules/ink/src` e la build web ufficiale di Luau in un unico script. La build web viene scaricata una volta e verificata con un checksum. Un worker nel browser la usa per compilare ed eseguire la storia, e ripete le scelte dopo ogni modifica.
