---
title: Rojo et autres éditeurs
description: Gardez les fichiers ink sur le disque, modifiez-les dans un autre éditeur et construisez-les dans une place avec Rojo.
sidebar:
  order: 6
---
Un projet de l’éditeur est un dossier dans `ServerStorage > InkStories`. Un projet [Rojo](https://rojo.space) peut construire le même dossier à partir de fichiers, ce qui permet d’écrire l’histoire dans un autre éditeur.

## Fichiers

```text
default.project.json
main.ink.json
story/main.ink
story/chapter.ink
```

Gardez les fichiers ink d’une histoire dans un seul dossier. `INCLUDE chapter.ink` trouve un fichier par son nom.

Enregistrez les fichiers en UTF-8. Les fins de ligne peuvent être LF ou CRLF, et une marque d’ordre d’octets (BOM) au début est acceptée. Rojo refuse un fichier texte dans un autre encodage.

## Fichier de projet

```json
{
	"name": "story",
	"syncRules": [
		{ "pattern": "*.ink", "use": "text", "suffix": "" },
		{ "pattern": "*.ink.json", "use": "text", "suffix": ".ink.json" }
	],
	"tree": {
		"$className": "DataModel",
		"ServerStorage": {
			"InkStories": {
				"$className": "Folder",
				"$attributes": { "InkStoriesRoot": true },
				"Story": {
					"$className": "Folder",
					"$attributes": { "InkProject": true, "InkProjectVersion": 1, "InkMain": "main.ink" },
					"Sources": { "$path": "story" },
					"Compiled": { "$path": "main.ink.json" }
				}
			}
		}
	}
}
```

- `"suffix": ""` conserve `.ink` dans le nom de chaque fichier. Sans lui, Rojo nomme les objets `main` et `chapter`, et l’éditeur ne peut pas ouvrir le projet.
- `InkMain` est le nom du fichier principal.
- `Compiled` est l’histoire que le jeu exécute. Sans cette entrée, la place ne contient que les fichiers ink : ouvrez le projet dans l’éditeur et choisissez **Enregistrer le projet dans la place** pour construire l’histoire.

## Construction

```sh
ink-luau compile -o main.ink.json story/main.ink
rojo build -o game.rbxl
```

La première commande est décrite dans [Ligne de commande](../../guides/command-line/). Exécutez à nouveau les deux après une modification des fichiers.

Une histoire enregistrée depuis l’éditeur dans Studio modifie la place et non les fichiers.

## Synchronisation en direct

```sh
rojo serve
```

Connectez le plugin Rojo dans Studio. Une modification enregistrée dans un fichier arrive dans la place, et un projet ouvert dans l’éditeur la suit. Le texte non enregistré dans l’éditeur est conservé. Si le même fichier a changé dans l’éditeur et sur le disque, l’éditeur conserve votre texte comme brouillon local.

Tant que le projet est ouvert, l’éditeur écrit aussi une nouvelle version dans `Compiled` après une telle modification, en une étape que Studio peut annuler. La version est créée à partir des fichiers enregistrés. Le texte non enregistré de l’éditeur n’en fait pas partie. Des fichiers qui ne compilent pas laissent la version enregistrée telle quelle. Pour désactiver ce comportement, décochez **Reconstruire après un changement externe** dans les paramètres de l’éditeur.

L’état **Enregistré. Jeu sur la version précédente.** signifie que `Compiled` est plus ancien que les fichiers ink. Exécutez à nouveau la commande de compilation. Si le fichier de projet n’a pas d’entrée `Compiled`, choisissez **Enregistrer le projet dans la place**.

Quand Rojo se connecte, il écrit les fichiers par-dessus ce que l’éditeur a enregistré. Faites dans les fichiers les modifications que vous voulez conserver. Cela inclut `Compiled` quand le fichier de projet a une entrée pour lui.
