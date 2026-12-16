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
| `pnpm test` | Runs the engine of the playground, and checks the links of the built site |
| `pnpm run deploy` | Builds, tests and publishes the site. For maintainers, after `pnpm wrangler login` |

## Pages

- Guides are in `site/src/content/docs`.
- The pages in `reference` are written by `tools/reference.mjs` from the types and comments in `src`, `roblox` and `index.d.ts`. Change the comment there, not the page. Run `pnpm prepare-files` to write them again.
- Link to other pages with relative addresses, such as `../../guides/play/`.

## Playground

`tools/engine.mjs` joins the modules of `src` with the official web build of Luau into one script. The web build is downloaded once and checked against a checksum. A worker in the browser compiles and plays the story with it, and repeats the choices after each change.
