---
title: Comparer avec la version officielle d’ink
description: Comment le portage est testé par rapport au compilateur et au runtime d’inkle.
sidebar:
  order: 3
---

Les histoires de `tests/stories` ont été compilées et jouées par le programme C# officiel. Les tests comparent le JSON compilé, le texte, les tags, les choix, les erreurs et les sauvegardes de ce portage avec les résultats de ce programme.

## Ajouter une histoire

1. Ajoutez à `tests/stories/cases` un dossier contenant un `story.ink`, comme les autres.
2. Placez une copie d’[ink](https://github.com/inkle/ink) à côté de ce dépôt, au commit indiqué dans `agent/knowledge/upstream.md`.
3. Avec le SDK .NET 8 ou une version ultérieure, régénérez les résultats attendus :

   ```sh
   cd tools/reference
   dotnet build -c Release
   dotnet bin/Release/net8.0/ink-reference.dll tests ../../tests
   ```

4. Exécutez les tests.

## Suivre une nouvelle version d’ink

`agent/knowledge/upstream.md` indique le commit porté et décrit les étapes. En bref : lisez les modifications de `ink-engine-runtime` et de `compiler` depuis ce commit, portez-les, ajoutez des histoires pour le nouveau comportement et régénérez les résultats.
