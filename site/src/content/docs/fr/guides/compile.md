---
title: Compiler une histoire
description: Compilez du code source ink, gérez les erreurs et incluez d’autres fichiers.
sidebar:
  order: 1
---

```luau
local compiler = ink.Compiler.new(source, { sourceFilename = "ferry.ink" })
local story = assert(compiler:Compile())
local json = story:ToJson()
```

`Compile` renvoie une [`Story`](../../reference/story/) prête à être jouée. `ToJson` renvoie l’histoire compilée au format du compilateur officiel, pour que d’autres runtimes ink puissent la charger.

Toutes les options figurent dans la [référence de l’API](../../reference/compiler/#compileroptions).

## Erreurs et avertissements

Sans gestionnaire, une erreur dans la source est levée comme erreur Luau. Avec un `errorHandler`, les messages lui sont transmis et `Compile` renvoie `nil` après une erreur :

```luau
local compiler = ink.Compiler.new(source, {
	sourceFilename = "ferry.ink",
	errorHandler = function(message, severity)
		print(message) -- ERROR: 'ferry.ink' line 4: ...
	end,
})
```

La gravité est `"Error"`, `"Warning"`, ou `"Author"` pour une ligne `TODO:`. Le compilateur s’arrête à la première erreur.

## Inclure d’autres fichiers

La bibliothèque ne lit pas de fichiers. Pour `INCLUDE`, passez un `fileHandler` avec deux méthodes :

```luau
local files = {
	["main.ink"] = "INCLUDE shop.ink\n-> shop",
	["shop.ink"] = "=== shop ===\nThe shop is closed.\n-> END",
}

local compiler = ink.Compiler.new(files["main.ink"], {
	sourceFilename = "main.ink",
	fileHandler = {
		-- Transforme le nom qui suit INCLUDE en chemin ou en clé
		ResolveInkFilename = function(_, name)
			return name
		end,
		LoadInkFileContents = function(_, key)
			return files[key]
		end,
	},
})
```

La [commande `compile`](../command-line/#compile) et le [plugin Studio](../../roblox/studio-plugin/) s’en chargent pour vous.

## Compter toutes les visites

L’histoire compilée ne compte que les visites des knots et des stitches dont elle utilise le compteur. Définissez `countAllVisits = true` si le jeu lit les compteurs avec [`VisitCountAtPathString`](../../reference/story-state/#visitcountatpathstring).
