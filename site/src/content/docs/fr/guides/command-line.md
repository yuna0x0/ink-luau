---
title: Ligne de commande
description: Compilez des histoires et collectez les textes à traduire avec Lune.
sidebar:
  order: 5
---

**Dans un projet Lune**

```sh
pesde add yuna0x0/ink_cli --target lune --dev --alias ink-luau
pesde install
ink-luau compile -o story.json story.ink
ink-luau strings story.json strings.csv
```

Le dépôt contient deux commandes pour [Lune](https://lune-org.github.io/docs). Exécutez-les dans le dossier du dépôt après `rokit install`.

## compile

Compile un fichier ink en JSON.

```sh
lune run tools/lune/compile ferry.ink
lune run tools/lune/compile -c -o story.json ferry.ink
```

| Option | Signification |
| --- | --- |
| `-o PATH` | Le fichier de sortie. Par défaut : le nom du fichier d’entrée suivi de `.json` |
| `-c`, `--count-all-visits` | Compte les visites de tous les knots, stitches, choix et gathers |

`INCLUDE` est relatif au dossier du fichier principal et ne peut pas en sortir.

Les fichiers source sont en UTF-8. Les fins de ligne peuvent être LF ou CRLF, et une marque d’ordre d’octets (BOM) au début est acceptée. Le compilateur lit aussi les fichiers UTF-16 et UTF-32 avec une marque d’ordre des octets, y compris les fichiers chargés avec `INCLUDE`.

## strings

Collecte les textes d’une histoire compilée dans une table pour la localisation de Roblox.

```sh
lune run tools/lune/strings story.ink.json strings.csv
```

Exécutez à nouveau la commande après une modification de l’histoire : elle conserve les traductions du fichier. Voir [Traductions](../../roblox/translations/).
