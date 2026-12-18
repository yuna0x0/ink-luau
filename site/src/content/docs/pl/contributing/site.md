---
title: Ta witryna
description: Pracuj nad dokumentacją i playgroundem.
sidebar:
  order: 5
---

Witryna jest zbudowana za pomocą [Astro](https://astro.build) i [Starlight](https://starlight.astro.build). Wymaga Node 22.12 lub nowszego oraz [pnpm](https://pnpm.io).

```sh
cd site
pnpm install
pnpm dev
```

| Polecenie | Przeznaczenie |
| --- | --- |
| `pnpm dev` | Uruchamia witrynę na Twoim komputerze i uwzględnia zmiany na stronach |
| `pnpm build` | Zapisuje witrynę w `site/dist` |
| `pnpm test` | Uruchamia silnik playgroundu oraz sprawdza tłumaczenia i linki zbudowanej witryny |
| `pnpm run deploy` | Buduje, testuje i publikuje witrynę. Dla opiekunów projektu, po `pnpm wrangler login` |

## Strony

- Poradniki są w `site/src/content/docs`.
- Strony w `reference` tworzy `tools/reference.mjs` z typów i komentarzy w `modules/ink/src`, `modules/roblox/src` i `modules/ink/index.d.ts`. Zmień komentarz tam, a nie stronę. Uruchom `pnpm prepare-files`, aby utworzyć je ponownie.
- Do innych stron linkuj adresami względnymi, takimi jak `../../guides/play/`.

## Tłumaczenia

Witryna jest dostępna w językach Roblox Studio. Dokumentacja API jest tylko po angielsku.

- Strony są w osobnym folderze dla każdego języka, na przykład `site/src/content/docs/ja`. Strona bez tłumaczenia jest pokazywana po angielsku.
- Teksty nagłówka, stopki i playgroundu są w `site/src/content/i18n`.
- Historie playgroundu są w `site/src/playground/examples`.
- Terminy ink, takie jak knot i divert, pozostają po angielsku. Kod jest taki sam we wszystkich językach, z wyjątkiem komentarzy.
- Jeśli zmieniasz angielską stronę, zmień też jej tłumaczenia. `node tools/translations.mjs ja` porównuje nagłówki, kod, linki i listy danego języka z angielskimi stronami.

Tłumaczenia powstały przy użyciu AI i nie zostały sprawdzone przez rodzimych użytkowników języka. Poprawki są mile widziane.

## Playground

`tools/engine.mjs` łączy moduły z `modules/ink/src` z oficjalną kompilacją Luau dla przeglądarek w jeden skrypt. Ta kompilacja jest pobierana raz i sprawdzana za pomocą sumy kontrolnej. Worker w przeglądarce kompiluje i odtwarza za jej pomocą historię i powtarza wybory po każdej zmianie.
