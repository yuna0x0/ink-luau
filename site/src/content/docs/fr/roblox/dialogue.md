---
title: Boîte de dialogue
description: Affichez les tours avec DialogueView, et ajoutez des sons, des animations et des caméras.
sidebar:
  order: 3
---

`DialogueView` affiche les lignes d’un tour l’une après l’autre, puis ses choix. Il fonctionne à la souris, au toucher, au clavier et à la manette, et s’adapte aux téléphones, aux tablettes, aux ordinateurs et aux téléviseurs. Copiez le module et modifiez-le pour l’adapter à votre jeu.

![Une conversation avec un capitaine dans un jeu Roblox, avec trois choix](~/assets/screenshots/game.webp)

![La même conversation sur un téléphone](~/assets/screenshots/game-phone.webp)

## Qui parle

Un tag affiche un nom au-dessus du texte :

```ink
The ferry leaves soon. # speaker: Captain
```

## Sons, animations et caméra

`onLine` reçoit chaque ligne avec ses tags au moment où elle apparaît, et `onType` chaque caractère :

```luau
DialogueView.new({
	parent = playerGui,
	onChoose = choose,
	onLine = function(line)
		for _, tag in line.tags do
			local name = string.match(tag, "^anim: (.*)$")
			if name then
				playAnimation(name)
			end
		end
	end,
	onType = function(line, character)
		if character ~= " " then
			typingSound:Play()
		end
	end,
})
```

`onType` n’est pas appelé pour le reste d’une ligne dont le joueur demande l’affichage complet, ni lorsque les mouvements sont réduits, car le texte apparaît alors d’un seul coup.

## Sans serveur

La vue ne dépend pas de `Server` ni de `Client`. Une histoire qui s’exécute sur le client peut afficher ses lignes avec la même structure de tour :

```luau
view:Show({
	id = 1,
	lines = { { text = "Hello!", tags = { "speaker: Captain" } } },
	choices = { { index = 1, text = "Hi.", tags = {} } },
})
```

N’exécutez une histoire sur le client que si elle n’a pas d’effets durables, car les joueurs peuvent modifier ce que fait leur client.

Toutes les options et méthodes figurent dans la [référence de l’API](../../reference/dialogue-view/).
