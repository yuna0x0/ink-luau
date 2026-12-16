---
title: Jouer une histoire
description: Lisez les lignes et les choix, sauvegardez la progression et gardez un jeu fluide.
sidebar:
  order: 2
---

```luau
local story = ink.Story.new(json)

while story.canContinue do
	local line = story:Continue()
	print(line, story.currentTags)
end
for _, choice in story.currentChoices do
	print(choice.index, choice.text, choice.tags)
end
story:ChooseChoiceIndex(1)
```

Les noms sont ceux du runtime C#. Le guide [Running your ink](https://github.com/inkle/ink/blob/master/Documentation/RunningYourInk.md) d’inkle s’applique donc aussi.

## Différences avec C#

- L’index du premier choix est 1. Les sauvegardes conservent les numéros de C# et fonctionnent donc dans les deux.
- Les événements comme `onError` sont des champs qui contiennent une seule fonction.
- Un nombre Luau entier devient un entier ink. Voir [Nombres et listes](../values/).
- `EvaluateFunction` renvoie le résultat et le texte affiché.

## Gérer les erreurs

Définissez `onError` pour recevoir les erreurs et les avertissements de l’histoire. Sinon, `Continue` les signale par une erreur Luau.

```luau
story.onError = function(message, errorType)
	warn(errorType, message)
end
```

Après une `"Error"`, le flow actuel de l’histoire s’arrête. Après un `"Warning"`, il continue.

## Commencer à un knot

`ChoosePathString` va à un knot ou à un stitch. Les arguments supplémentaires sont transmis à ses paramètres :

```luau
story:ChoosePathString("shop.counter")
story:ChoosePathString("greet", true, "Mira")
```

## Sauvegarder et charger

`story.state` est la progression du joueur :

```luau
local saved = story.state:ToJson()

local story = ink.Story.new(json)
story.state:LoadJson(saved)
```

La sauvegarde contient les variables, les compteurs de visites, les flows et les choix actuels, mais pas l’histoire elle-même. Une sauvegarde non valide lève une erreur et laisse l’état inchangé.

:::caution
Chargez uniquement des sauvegardes qui proviennent de votre propre stockage. Une sauvegarde peut modifier n’importe quelle variable de l’histoire.
:::

## Limiter la durée

Une histoire peut contenir de longs calculs ou une boucle sans fin. `ContinueAsync` s’arrête après un nombre donné de millisecondes et reprend la même ligne à l’appel suivant :

```luau
-- Une fois par frame
if story.canContinue then
	story:ContinueAsync(4)
	if story.asyncContinueComplete then
		print(story.currentText)
	end
end
```

`canContinue` reste vrai jusqu’à ce que la ligne soit complète.

## Flows

Les flows sont des positions distinctes dans une même histoire, qui partagent ses variables, par exemple deux conversations simultanées :

```luau
story:SwitchFlow("radio")
story:ChoosePathString("radio_news")
print(story:Continue())
story:SwitchToDefaultFlow()
```
