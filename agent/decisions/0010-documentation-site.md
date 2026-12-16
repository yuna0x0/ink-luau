# 0010: Documentation site

Date: 2026-12-16. Stage 7. For the owner's review.

`site/` is an Astro site with Starlight, based on [luau-lang/site](https://github.com/luau-lang/site) at `1cd6a91`. The header, footer and styles come from it. Its other parts were not needed or replaced:

- Astro 7 and Starlight 0.43 instead of 5 and 0.37. The page frame of Starlight changed in between, so the footer is added around the current one instead of a copy of the old one. pnpm instead of npm, as in the rest of the repository.
- The greys of the logo instead of Luau's blue, as requested by the owner. Links are underlined, because they have no colour of their own.
- Inter and JetBrains Mono (OFL) instead of Builder Sans and Builder Mono, whose licence the template does not state.
- No news, custom scroll bar or embedded `play.luau.org`.
- The cat in the footer was requested by the owner after the one on Luau's site. No drawn source with a clear licence was found for that pose, so it was drawn as an SVG for this site.

## Versions

`@astrojs/mdx` is held at 8.1.6 in `pnpm-workspace.yaml`. Newer ones need Astro 7.5.2, which was less than a day old and therefore held back by pnpm. Remove the entry when Starlight and Astro install with one version of `@astrojs/markdown-satteri` without it.

## API reference

`tools/reference.mjs` reads the exported types and the comments of `src/` and `roblox/`, and includes `index.d.ts`. The pages are not committed. The build fails if a public member has no comment, or if a member of `Story` is in no section.

## Playground

- The official web build of Luau 0.750 runs the library, the same version as in `rokit.toml`. `tools/engine.mjs` downloads it once and checks its SHA256. Update both together.
- The build has no `require`, so the modules of `src/` are joined into one chunk.
- It passes text on its stack, where about 64 KB fit, and its memory is fixed at 16 MB. `runner.js` writes the source to the end of the memory of a new instance instead. Luau copies it before it allocates anything else.
- Each run starts in a new state, so a request repeats all choices with the same random seed. A run took about 40 ms in Node for a small story.
- The worker is stopped after 5 seconds, and a turn after 500 lines.
- The engine is 4.7 MB, or 1.4 MB compressed. Pages with small examples load it after a click on Play.
- **Copy link** puts the compressed story in the part of the address after `#`, which browsers do not send to the server.

## Languages

The owner asked for the languages of Roblox Studio, the same 15 as in the [plugin](0008-studio-plugin.md#language).

- Starlight shows a page without a translation in English, with a note. The API reference uses this: it is generated from comments in English.
- Code, inline code and terms of ink are the same in all languages, as in the plugin. Comments in code and the stories of the playground are translated.
- The headings of a translated page get the anchors of the English page (`src/heading-ids.mjs`), so the links are the same in all languages.
- `tools/translations.mjs` compares the structure of each page with the English one, `tools/test.mjs` plays the stories of all languages and compares the number of lines and choices, and `tools/links.mjs` compares the anchors.
- Pagefind 1.6 does not choose the language of its own texts, so they are in `src/content/i18n` too (`pagefind.*`), taken from its translations.
- The site does not redirect by the language of the browser. Visitors choose it in the header, or in the footer of pages without a menu on small screens.
- Messages of the compiler and the runtime are in English, as in the plugin.

## Images

The screenshots are WebP files in `site/src/assets/screenshots/` and are served unchanged. Use `node tools/screenshots.mjs FOLDER` to prepare the WebPs from local captures.

## Publishing

The homepage, footer and Studio editor guide use `site/src/links.ts` to read public URLs from `site/src/destinations.json`. The site test compares the built pages with those destinations and `README.md`.

Cloudflare Pages at [ink-luau.yuna0x0.com](https://ink-luau.yuna0x0.com), requested by the owner. `ink-luau.pages.dev` shows the same site and names the first address as the canonical one. GitHub Pages was considered: it needs no other account, but a paid plan while the repository is private, and it would put the site in a folder. `SITE_URL` sets another address, also one with a folder.

The Pages project is connected to the GitHub repository. Cloudflare builds each push to `main` and publishes it, and gives other branches a preview address. The settings are in the dashboard:

| Setting | Value |
| --- | --- |
| Root directory | `site` |
| Build command | `pnpm build && pnpm test`, so that a failed test stops the deployment |
| Output directory | `dist` |
| Build watch paths | `site/*`, `src/*`, `roblox/*`, `assets/branding/*`, `index.d.ts`, `LICENSE`, `THIRD-PARTY-NOTICES.md` |
| Node | `site/.node-version` |

`pnpm run deploy` still uploads the site from a computer. It needs `wrangler login`. wrangler 4 creates new Pages projects as Workers unless `--force` is given. This one was created with `--force`, so that it has a `pages.dev` address, and later commands do not need it.

The owner asked to replace wrangler with Cloudflare's `cf` CLI if that supports Pages. Version 1.1.0 does not (2026-12-16): `cf pages deploy` ends with a message that names `npx wrangler pages deploy`, and `cf migrate` refuses a Pages project. `cf deploy` would need a move from Pages to Workers.
