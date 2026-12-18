---
title: Este sitio
description: Trabaja en la documentación y en el playground.
sidebar:
  order: 5
---

El sitio está hecho con [Astro](https://astro.build) y [Starlight](https://starlight.astro.build). Necesita Node 22.12 o posterior y [pnpm](https://pnpm.io).

```sh
cd site
pnpm install
pnpm dev
```

| Comando | Función |
| --- | --- |
| `pnpm dev` | Ejecuta el sitio en tu equipo y sigue los cambios de las páginas |
| `pnpm build` | Escribe el sitio en `site/dist` |
| `pnpm test` | Ejecuta el motor del playground y comprueba las traducciones y los enlaces del sitio generado |
| `pnpm run deploy` | Genera, prueba y publica el sitio. Para responsables del proyecto, después de `pnpm wrangler login` |

## Páginas

- Las guías están en `site/src/content/docs`.
- `tools/reference.mjs` escribe las páginas de `reference` a partir de los tipos y comentarios de `modules/ink/src`, `modules/roblox/src` e `modules/ink/index.d.ts`. Cambia el comentario ahí, no la página. Ejecuta `pnpm prepare-files` para volver a escribirlas.
- Enlaza a otras páginas con direcciones relativas, como `../../guides/play/`.

## Traducciones

El sitio tiene los idiomas de Roblox Studio. La referencia de la API está solo en inglés.

- Las páginas están en una carpeta para cada idioma, como `site/src/content/docs/ja`. Una página sin traducción se muestra en inglés.
- Los textos del encabezado, del pie de página y del playground están en `site/src/content/i18n`.
- Las historias del playground están en `site/src/playground/examples`.
- Los términos de ink, como knot y divert, se dejan en inglés. El código es igual en todos los idiomas, excepto los comentarios.
- Si cambias una página en inglés, cambia también sus traducciones. `node tools/translations.mjs ja` compara los encabezados, el código, los enlaces y las listas de un idioma con las páginas en inglés.

Las traducciones se hicieron con IA y no las han revisado hablantes nativos. Las correcciones son bienvenidas.

## Playground

`tools/engine.mjs` une los módulos de `modules/ink/src` con la versión web oficial de Luau en un solo script. La versión web se descarga una vez y se verifica con una suma de comprobación. Un worker del navegador compila y ejecuta la historia con ese script, y repite las elecciones después de cada cambio.
