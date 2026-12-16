---
title: Wtyczka do Studio
description: Pracuj nad wtyczką i jej tłumaczeniami.
sidebar:
  order: 4
---

## Budowanie

```sh
rojo build plugin.project.json -o InkStudio.rbxm
```

Skopiuj plik do lokalnego folderu Plugins w Studio. Części, które nie używają API Studio, takie jak podświetlanie, podpowiedzi i podgląd, są w `plugin/core` i mają testy w `tests/authoring.luau`. Resztę sprawdź ręcznie w Studio, w jasnym i ciemnym motywie oraz przy najmniejszym rozmiarze okna.

## Tłumaczenie

Każdy język to plik w `plugin/core/languages` z tymi samymi kluczami co `en.luau`.

- Aby poprawić tłumaczenie, zmień jego plik.
- Aby dodać język, skopiuj `en.luau`, nazwij kopię zgodnie z kodem języka (locale) i dodaj ją do `Language.all` w `plugin/core/Language.luau`.
- Zachowaj `{name}` w tekście: zastępuje je wartość.
- Terminy ink, takie jak knot i divert, pozostają po angielsku.

Testy sprawdzają, czy każdy język ma wszystkie klucze i wartości. Tłumaczenia powstały przy użyciu AI i nie zostały sprawdzone przez rodzimych użytkowników języka. Poprawki są mile widziane.
