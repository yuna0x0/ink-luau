# tree-sitter for the Studio editor panel, 2026-12-16

Question from the owner: can the editor panel reuse an existing tree-sitter grammar for ink instead of a highlighter written from scratch?

## Findings

- The tree-sitter runtime and its generated parsers are C. Roblox cannot load native libraries or WebAssembly.
- `xNasuni/luau-web` (MIT) runs Luau inside browsers and Node.js, by compiling Luau to WebAssembly. That is the opposite direction, so it does not help inside Studio. It could run the finished port in a web playground or in Node.js tests.
- The Lua bindings found (`euclidianAce/ltreesitter`, `xcb-xwii/lua-tree-sitter`) are C modules around that runtime, so they cannot load in Roblox either.

| Grammar | Licence | Notes |
| --- | --- | --- |
| `wldmr/tree-sitter-ink` | MPL-2.0 | States support for syntax up to ink 1.2.0. Has highlight queries. `parser.c` is 1.3 MB and there is a C scanner |
| `rhizoome/tree-sitter-ink2` | MIT or Apache-2.0 | README says code and conditions are not parsed further. `parser.c` is 233 KB and there is a C scanner |

## Approaches

1. **Translate WebAssembly to Luau.** `SovereignSatellite/Spider` (AGPL-3.0) supersedes `Wasynth` (GPL-3.0). Open: whether the generated code contains parts under those licences, its size, and its speed while typing.
2. **Port the tree-sitter runtime to Luau.** Parse tables are generated from the grammar; the C scanner is ported by hand. `parser.c`, `lexer.c`, `stack.c`, `subtree.c` and `query.c` alone are about 330 KB of C. Open: effort and speed.
3. **Use the ink parser from stage 3.** It exists anyway, carries no extra licence, and accepts exactly what the compiler accepts. Open: keeping highlighting stable while a line is incomplete, and speed on large files.

Suggested starting point: 3, with a tree-sitter grammar used outside Roblox to check the highlighting. The spike (TRACKER 9) should measure 1 and 3 on the same large story before a decision. External editors can use either grammar directly.
