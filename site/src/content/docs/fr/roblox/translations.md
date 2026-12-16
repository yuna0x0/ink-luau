---
title: Traductions
description: Traduisez les lignes et les choix avec les tables de localisation de Roblox.
sidebar:
  order: 4
---

## Marquer les textes

Donnez une clé à une ligne ou à un choix avec le tag `loc`, et transmettez ses variables avec `arg` :

```ink
You have {coins} coins. # loc: purse # arg coins: {coins}
* [Goodbye. # loc: bye]
```

## Les collecter

[Compilez l’histoire](../../guides/command-line/), puis créez une table :

```sh
lune run tools/lune/strings story.ink.json strings.csv
```

Une variable apparaît sous la forme `{name}` dans la table, et une traduction peut la placer ailleurs dans la phrase. Ajoutez une colonne pour chaque langue et importez le fichier comme `LocalizationTable` dans Studio. Exécutez à nouveau la commande après une modification de l’histoire : elle conserve les traductions.

La [table de traduction de The Last Ferry](https://github.com/yuna0x0/ink-luau/blob/main/example/strings.csv) contient les 15 langues et les arguments pour les pièces et les traversées.

La démo utilise aussi `ui.talk`, `ui.captain` et `ui.clerk` pour les invites d’interaction. Avec `translateSpeaker`, `DialogueView` affiche les mêmes noms au-dessus du dialogue et conserve les balises `speaker` d’origine pour les animations.

## Les afficher

Sur le client, passez `translate` à la [boîte de dialogue](../dialogue/) :

```luau
local Localisation = require(InkRoblox.Localisation)
local translator = Localisation.getTranslator()

DialogueView.new({
	parent = playerGui,
	onChoose = choose,
	translate = function(item)
		return Localisation.translate(translator, item)
	end,
})
```

`getTranslator` utilise la langue du joueur local et attend que les tables soient chargées. Un texte sans clé ou sans traduction s’affiche tel qu’il est dans l’histoire.

Dans Studio, ouvrez **Test > Player Emulator**, cochez **Enable Test Profile** et choisissez la langue dans **Locale** avant de lancer le test. Si vous changez de langue, arrêtez le test et relancez-le.
