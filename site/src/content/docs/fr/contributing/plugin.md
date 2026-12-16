---
title: Plugin Studio
description: Travaillez sur le plugin et ses traductions.
sidebar:
  order: 4
---

## Construire

```sh
rojo build plugin.project.json -o InkStudio.rbxm
```

Copiez le fichier dans le dossier Plugins local de Studio. Les parties qui n’utilisent pas les API de Studio, comme la coloration syntaxique, les suggestions et l’aperçu, sont dans `plugin/core` et ont des tests dans `tests/authoring.luau`. Vérifiez le reste à la main dans Studio, avec le thème clair et le thème sombre, et à la taille de fenêtre minimale.

## Traduire

Chaque langue est un fichier de `plugin/core/languages` avec les mêmes clés que `en.luau`.

- Pour corriger une traduction, modifiez son fichier.
- Pour ajouter une langue, copiez `en.luau`, donnez-lui le nom du code de langue et ajoutez-la à `Language.all` dans `plugin/core/Language.luau`.
- Conservez `{name}` dans un texte : une valeur le remplace.
- Les termes d’ink, comme knot et divert, restent en anglais.

Les tests vérifient que chaque langue contient toutes les clés et toutes les valeurs. Les traductions ont été faites avec l’IA et n’ont pas été relues par des locuteurs natifs. Les corrections sont les bienvenues.
