---
title: This site
description: Work on the documentation and the playground.
sidebar:
  order: 5
---

The site is made with [Astro](https://astro.build) and [Starlight](https://starlight.astro.build). It needs Node 22.12 or later and [pnpm](https://pnpm.io).

```sh
cd site
pnpm install
pnpm dev
```

| Command | Purpose |
| --- | --- |
| `pnpm dev` | Runs the site on your computer and follows changes of the pages |
| `pnpm build` | Writes the site to `site/dist` |
| `pnpm test` | Runs the engine of the playground, and checks the translations and the links of the built site |
| `pnpm run deploy` | Builds, tests and publishes the site. For maintainers, after `pnpm wrangler login` |

## Pages

- Guides are in `site/src/content/docs`.
- The pages in `reference` are written by `tools/reference.mjs` from the types and comments in `modules/ink/src`, `modules/roblox/src` and `modules/ink/index.d.ts`. Change the comment there, not the page. Run `pnpm prepare-files` to write them again.
- Link to other pages with relative addresses, such as `../../guides/play/`.

## Translations

The site has the languages of Roblox Studio. The API reference is in English only.

- Pages are in a folder for each language, such as `site/src/content/docs/ja`. A page without a translation is shown in English.
- The texts of the header, the footer and the playground are in `site/src/content/i18n`.
- The stories of the playground are in `site/src/playground/examples`.
- Terms of ink, such as knot and divert, stay in English. Code is the same in all languages, except for its comments.
- If you change an English page, change its translations too. `node tools/translations.mjs ja` compares the headings, code, links and lists of a language with the English pages.

The translations were made with AI and have not been reviewed by native speakers. Corrections are welcome.

## Playground

`tools/engine.mjs` joins the modules of `modules/ink/src` with the official web build of Luau into one script. The web build is downloaded once and checked against a checksum. A worker in the browser compiles and plays the story with it, and repeats the choices after each change.
