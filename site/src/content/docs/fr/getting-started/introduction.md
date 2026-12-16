---
title: Introduction
description: Ce que sont ink et ink-luau, et ce qu’il faut pour votre projet.
sidebar:
  order: 1
---

[ink](https://www.inklestudios.com/ink/) est un langage de script créé par inkle pour les histoires à choix. Une histoire est un fichier texte qui contient aussi ses embranchements, ses variables et sa logique :

```ink
The last ferry of the day waits at the pier.
* [Go aboard] You step onto the deck.
* [Wait] The ferry leaves without you.
- -> END
```

ink-luau est un portage communautaire en Luau du compilateur et du runtime d’ink. Le jeu demande à l’histoire sa prochaine ligne et les choix actuels, puis décide comment les afficher.

## Que faut-il utiliser ?

| Vous voulez | Utilisez |
| --- | --- |
| Jouer une histoire dans un programme Luau quelconque | Le [module ink](../../guides/play/) |
| Écrire des histoires dans Roblox Studio | Le [plugin Studio](../../roblox/studio-plugin/) |
| Gérer des conversations dans un jeu Roblox | [InkRoblox](../../roblox/games/), qui contient le module ink |
| Écrire le jeu en TypeScript | Le [paquet npm](../../roblox/roblox-ts/) |
| Compiler des histoires en ligne de commande | Les [commandes Lune](../../guides/command-line/) |

## Compatibilité

- Le portage suit ink 1.2.1 plus un commit ([`4011b8c`](https://github.com/inkle/ink/commit/4011b8c0a01828c61dd2331613c1038a3a5f294b)).
- Les histoires compilées par inklecate ou Inky peuvent être chargées si leur format est en version 18 à 21.
- Les sauvegardes utilisent le format du runtime officiel, version 10.
- Le module ink utilise uniquement la bibliothèque standard de Luau. Il est testé dans Roblox Studio, dans Lune et avec l’outil en ligne de commande de Luau.

## Étapes suivantes

- [Installez](../installation/) la bibliothèque, puis [créez une première histoire](../first-story/).
- Vous débutez avec ink ? Suivez la [visite guidée d’ink](../tour/) ou ouvrez le [bac à sable](../../playground/).
