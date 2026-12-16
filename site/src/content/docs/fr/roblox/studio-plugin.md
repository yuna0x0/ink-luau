---
title: Plugin Studio
description: Écrivez, prévisualisez et enregistrez des histoires ink dans Roblox Studio.
sidebar:
  order: 1
---

## Installer

1. Construisez le plugin avec `rojo build plugin.project.json -o InkStudio.rbxm`.
2. Copiez `InkStudio.rbxm` dans le dossier Plugins local de Studio et redémarrez Studio.
3. En mode édition, ouvrez **ink** dans la barre d’outils Plugins.

## Écrire une histoire

- Essayez l’exemple, cliquez sur **Nouveau** pour créer une histoire, ou sur **Importer** pour sélectionner des fichiers `.ink` en UTF-8. Sélectionnez ensemble le fichier principal et tous les fichiers qu’il inclut. Les noms de fichiers doivent être uniques, même entre dossiers différents.
- Le plugin commence par `main.ink` s’il existe, sinon par le premier fichier. Pour changer de fichier principal, sélectionnez un onglet et cliquez sur **Définir principal**.
- Les onglets sont les fichiers ouverts. **×** ferme un onglet, et le fichier reste dans le projet. Le bouton de liste placé avant les onglets affiche tous les fichiers du projet. Ouvrez-y un fichier, ou cliquez sur **Renommer** ou **Supprimer**. Un double-clic sur un onglet renomme aussi son fichier. Un fichier supprimé disparaît de la place à l’enregistrement.
- **+** ajoute un fichier, avec sa ligne `INCLUDE` dans le fichier principal. Renommer ou supprimer un fichier modifie aussi les lignes qui l’incluent. Le fichier principal ne peut pas être supprimé.
- Cliquez sur une suggestion pour l’insérer, et sur un message en bas pour aller à sa ligne. La ligne et la colonne du curseur sont indiquées dans le coin inférieur.

## Aperçu

L’aperçu se met à jour après une pause dans la saisie et conserve les choix déjà faits.

- **Jouer** permet de choisir le knot ou le stitch de départ.
- **Retour** revient à un choix précédent.
- **État** affiche les variables.

L’aperçu ne dispose pas des fonctions du jeu. Une fonction `EXTERNAL` utilise sa [fonction de repli en ink](../../guides/game/#external-functions).

## Enregistrer

Cliquez sur **Enregistrer** une fois l’histoire compilée, puis enregistrez la place dans Studio. Jusque-là, les modifications n’existent qu’en mémoire. Les fichiers que vous avez importés ne sont pas modifiés.

Le projet se trouve dans l’Explorer, sous `ServerStorage.InkStories`. Double-cliquez sur l’un de ses fichiers pour l’ouvrir dans l’éditeur ink. Les fichiers sont des ModuleScripts sans code. Studio peut donc vous demander d’autoriser le plugin à ajouter des scripts. Pour ouvrir l’éditeur avec une touche, attribuez-en une à **Ouvrir l’éditeur ink** dans **File > Customize Shortcuts**.

## Utiliser l’histoire dans un jeu

`Stories.read` renvoie l’histoire compilée d’un projet, pour [`Server`](../games/) ou pour `ink.Story.new` :

```luau
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local Stories = require(ReplicatedStorage.InkRoblox.Stories)
local json = Stories.read(ServerStorage.InkStories.main)
```

## Langue

Le plugin utilise la langue de Studio (**File > Studio Settings**, **Language**) : allemand, anglais, espagnol, français, indonésien, italien, japonais, coréen, polonais, portugais du Brésil, thaï, turc, vietnamien, chinois simplifié et chinois traditionnel. Pour les autres langues, il s’affiche en anglais. Redémarrez Studio après un changement. Les messages du compilateur ink sont en anglais.
