---
title: Ce site
description: Travaillez sur la documentation et le bac à sable.
sidebar:
  order: 5
---

Le site est réalisé avec [Astro](https://astro.build) et [Starlight](https://starlight.astro.build). Il nécessite Node 22.12 ou une version ultérieure et [pnpm](https://pnpm.io).

```sh
cd site
pnpm install
pnpm dev
```

| Commande | Rôle |
| --- | --- |
| `pnpm dev` | Exécute le site sur votre ordinateur et suit les modifications des pages |
| `pnpm build` | Écrit le site dans `site/dist` |
| `pnpm test` | Exécute le moteur du bac à sable, et vérifie les traductions et les liens du site construit |
| `pnpm run deploy` | Construit, teste et publie le site. Pour les mainteneurs, après `pnpm wrangler login` |

## Pages

- Les guides sont dans `site/src/content/docs`.
- Les pages de `reference` sont écrites par `tools/reference.mjs` à partir des types et des commentaires de `modules/ink/src`, `modules/roblox/src` et `modules/ink/index.d.ts`. Modifiez le commentaire à cet endroit, pas la page. Exécutez `pnpm prepare-files` pour les réécrire.
- Utilisez des adresses relatives pour les liens vers d’autres pages, comme `../../guides/play/`.

## Traductions

Le site est disponible dans les langues de Roblox Studio. La référence de l’API est en anglais uniquement.

- Les pages sont dans un dossier par langue, comme `site/src/content/docs/ja`. Une page sans traduction s’affiche en anglais.
- Les textes de l’en-tête, du pied de page et du bac à sable sont dans `site/src/content/i18n`.
- Les histoires du bac à sable sont dans `site/src/playground/examples`.
- Les termes d’ink, comme knot et divert, restent en anglais. Le code est identique dans toutes les langues, à l’exception de ses commentaires.
- Si vous modifiez une page en anglais, modifiez aussi ses traductions. `node tools/translations.mjs ja` compare les titres, le code, les liens et les listes d’une langue avec les pages en anglais.

Les traductions ont été faites avec l’IA et n’ont pas été relues par des locuteurs natifs. Les corrections sont les bienvenues.

## Bac à sable

`tools/engine.mjs` réunit les modules de `modules/ink/src` et la version web officielle de Luau en un seul script. Cette version web est téléchargée une fois et vérifiée avec une somme de contrôle. Un worker dans le navigateur s’en sert pour compiler et jouer l’histoire, et refait les choix après chaque modification.
