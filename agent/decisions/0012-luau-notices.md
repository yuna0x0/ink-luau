# 0012. Luau license notices

Revised 17 December 2026. Keep Luau directives first. Include the project name, source address, MIT identifier, copyright without the package contact address and a pointer to `LICENSE` at the root of the source tree.

Use the copyright line from `LICENSE`. Retain ink’s copyright on the port and API tests, and both credits on generated reference fixtures. The logo, font, icon and demo script generators use `tools/luau-header.mjs`. The .NET generator embeds `tools/reference/fixture-header.txt`. Keep the separate font and icon notices with their data.

The [MIT text](https://opensource.org/license/mit) stays in the root license and the package archives. Rojo maps `LICENSE` and `THIRD-PARTY-NOTICES.md` to text values under `ink.LICENSE` so each standalone model and the demo include one copy. The plugin, integration and demo use the same library project.

Run `node tools/check-headers.mjs` from the repository root. Compare against the [notices](../../THIRD-PARTY-NOTICES.md) and the [upstream license](https://github.com/inkle/ink/blob/4011b8c0a01828c61dd2331613c1038a3a5f294b/LICENSE.txt) if a license or the source of a file changes.
