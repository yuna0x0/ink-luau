---
title: Studio plugin
description: Work on the plugin and its translations.
sidebar:
  order: 4
---

## Build

```sh
rojo build plugin.project.json -o InkStudio.rbxm
```

Copy the file to the local Plugins folder of Studio. Parts without Studio APIs, such as the highlighting, suggestions and preview, are in `plugin/core` and have tests in `tests/authoring.luau`. Check the rest by hand in Studio, in the light and the dark theme and at the smallest window size.

## Translate

Each language is a file in `plugin/core/languages` with the same keys as `en.luau`.

- To correct a translation, change its file.
- To add a language, copy `en.luau`, name it after the locale and add it to `Language.all` in `plugin/core/Language.luau`.
- Keep `{name}` in a text: a value replaces it.
- Terms of ink, such as knot and divert, stay in English.

The tests check that every language has all keys and values. The translations were made with AI and have not been reviewed by native speakers. Corrections are welcome.
