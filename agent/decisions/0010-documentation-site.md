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

## Publishing

[Cloudflare Pages](https://ink-luau.pages.dev), requested by the owner. GitHub Pages was considered: it needs no other account, but a paid plan while the repository is private, and it would put the site in a folder. `SITE_URL` sets another address, also one with a folder.

`pnpm run deploy` builds, tests and uploads the site. It needs `wrangler login`. CI builds and tests the site but does not deploy it. wrangler 4 creates new Pages projects as Workers unless `--force` is given. This one was created with `--force`, so that it has a `pages.dev` address, and later commands do not need it.
