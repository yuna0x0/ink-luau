# Third-party sources

Agent's reading of the licences on 2026-12-16, not legal advice. Check the licence again before copying code.

| Source | Licence | Use |
| --- | --- | --- |
| `inkle/ink` | MIT | Port from it. Keep the notice `Copyright (c) 2025 inkle Ltd.` and the licence text |
| `inkle/ink-unity-integration` | MIT | Port from it, with its notice |
| `inkle/inky` | [MIT text in README](https://github.com/inkle/inky/blob/3d46aa92bf1572797f35d338bf75e37bb047f2e3/README.md#license) | Reference for behaviour and appearance |
| `chromy/ink-proof` | MIT | Conformance cases, with its notice |
| `smwhr/tinta` | MIT | Reference for a Lua runtime. Add its notice if code is copied |
| `astrochili/narrator` | MIT | Reference. Its README lists threads, divert targets as variables, string evaluation into variables and parallel flows as unsupported |
| `luau-lang/site` | MIT | Template of `site/`. Its notice is in `THIRD-PARTY-NOTICES.md`. Do not take over Luau's logo, texts, images or its Builder fonts |
| `luau-lang/luau` | MIT | Its web build runs the playground. Downloaded by `site/tools/engine.mjs` with a checksum |
| Fira Mono Regular | SIL OFL 1.1 | StudioFonts copy for the bundled glyph sheet. Include the notice and license with the data |
| Lucide 0.468.0 | [ISC notice](../../assets/branding/lucide/LICENSE) with Feather credit | Selected SVGs and generated masks for the Studio plugin. Include the notice in the plugin and third-party notices |
| Blob cat emoji collections | Unclear | None copied. `site/src/assets/blob-cat.svg` was drawn for this project |
| `vlazed/rink` | No licence file | Do not copy from it |
| Yarn Spinner GDScript and Unreal | Yarn Spinner Public Licence | Do not read or use. Its terms exclude competing dialogue tools |
| yarnspinner.dev and its documentation | Site terms give no permission for AI tools to scrape it | Do not fetch |

- ink's README and inkle's ink page state no policy on the name or logo. The MIT licence grants no trademark rights, so describe the project as community-made and do not use inkle's logos without asking.
- Add every copied or ported source to a third-party notices file in the same change.
