---
title: Relier une histoire à un jeu
description: Appelez le jeu depuis l’histoire, et lisez ou modifiez l’histoire depuis le jeu.
sidebar:
  order: 3
---

| Pour | Utilisez |
| --- | --- |
| Appeler le jeu depuis l’histoire | Les [fonctions externes](#external-functions) |
| Indiquer comment présenter une ligne | Les [tags](#tags) |
| Partager des valeurs | Les [variables](#variables) |
| Interroger l’histoire | Les [fonctions de l’histoire](#functions-of-the-story) |

## Fonctions externes

Déclarez la fonction dans l’histoire. Une fonction ink du même nom est sa fonction de repli, pour les contextes où le jeu est absent, comme un aperçu :

```ink
EXTERNAL give(item)

* [Take the key]
	~ give("Key")
	You take the key.
- -> END

=== function give(item)
~ return
```

Liez la fonction Luau avant le premier `Continue` :

```luau
story:BindExternalFunction("give", function(item)
	table.insert(backpack, item)
end)
```

La fonction reçoit directement les arguments et peut renvoyer un nombre, un texte, un booléen ou une liste. Elle ne doit pas se suspendre (yield), car l’histoire est au milieu d’une étape.

### Fonctions sans effets

L’histoire s’exécute un peu en avance sur la ligne affichée, pour savoir si le texte suivant appartient à la même ligne. Par défaut, une fonction externe n’est pas appelée en avance. Passez `true` comme dernier argument pour une fonction qui ne fait que renvoyer une valeur. Elle peut alors être appelée plus tôt et plusieurs fois :

```luau
story:BindExternalFunction("coins", function()
	return player.coins
end, true)
```

Gardez le comportement par défaut pour tout ce qui modifie le jeu.

### Fonctions de repli

Définissez `story.allowExternalFunctionFallbacks = true` pour utiliser les fonctions ink à la place de tout ce qui n’est pas lié. Sinon, le premier `Continue` produit une erreur si une fonction manque.

## Tags

`currentTags` contient les tags de la ligne actuelle, `choice.tags` ceux d’un choix et `globalTags` ceux du début de l’histoire. Un tag est un texte sans forme imposée. Une forme courante est un nom suivi d’une valeur :

```ink
The door opens. # sound: door # speaker: Narrator
```

```luau
for _, tag in story.currentTags do
	local key, value = string.match(tag, "^(%w+): (.*)$")
	if key == "sound" then
		playSound(value)
	end
end
```

Les tags peuvent contenir des valeurs de l’histoire, par exemple `# mood: {mood}`.

## Variables

```luau
story.variablesState.health = 10
print(story.variablesState.health)

story:ObserveVariable("health", function(name, value)
	updateHealthBar(value)
end)
```

Seules les variables que l’histoire déclare avec `VAR` ou `LIST` peuvent être modifiées ou observées. Un observateur est appelé une fois après `Continue`, avec la dernière valeur.

## Fonctions de l’histoire

```luau
local result, text = story:EvaluateFunction("price", "sword")
```

Ce code appelle `=== function price(item)` dans l’histoire. La seconde valeur est le texte affiché par la fonction.

## Sécurité

- Une histoire ne peut appeler que les fonctions liées par le jeu. Le runtime n’exécute pas de code provenant d’une histoire ou d’une sauvegarde, et ne recherche pas de variables globales de Luau par leur nom.
- Vérifiez les arguments d’une fonction qui a un effet durable, comme pour toute autre entrée.
- Dans un jeu multijoueur, exécutez l’histoire sur le serveur. Voir [Jeux Roblox](../../roblox/games/).
