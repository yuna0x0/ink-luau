# tree-sitter for the Studio editor panel, 2026-12-16

Question from the owner: can the editor panel reuse an existing tree-sitter grammar for ink instead of a highlighter written from scratch?

## Findings

- The tree-sitter runtime and its generated parsers are C. Roblox cannot load native libraries or WebAssembly.
- `xNasuni/luau-web` (MIT) runs Luau inside browsers and Node.js, by compiling Luau to WebAssembly. That is the opposite direction, so it does not help inside Studio. It could run the finished port in a web playground or in Node.js tests.
- The Lua bindings found (`euclidianAce/ltreesitter`, `xcb-xwii/lua-tree-sitter`) are C modules around that runtime, so they cannot load in Roblox either.

| Grammar | Licence | Notes |
| --- | --- | --- |
| `wldmr/tree-sitter-ink` | MPL-2.0 | States support for syntax up to ink 1.2.0. Has highlight queries. `parser.c` is 1.3 MB and there is a C scanner |
| [rhizoome/tree-sitter-ink](https://github.com/rhizoome/tree-sitter-ink/tree/3bafa20b888b97a505164fa9ee3812c331b2b809) | MIT or Apache-2.0 | README says code and conditions are not parsed further. `parser.c` is 233 KB and there is a C scanner |

## Approaches

1. **Translate WebAssembly to Luau.** `SovereignSatellite/Spider` (AGPL-3.0) supersedes `Wasynth` (GPL-3.0). Open: whether the generated code contains parts under those licences, its size, and its speed while typing.
2. **Port the tree-sitter runtime to Luau.** Parse tables are generated from the grammar. The C scanner is ported by hand. `parser.c`, `lexer.c`, `stack.c`, `subtree.c` and `query.c` alone are about 330 KB of C. Open: effort and speed.
3. **Use the ink parser from stage 3.** It exists anyway, carries no extra licence, and accepts exactly what the compiler accepts. Open: keeping highlighting stable while a line is incomplete, and speed on large files.

## Measurements for tracker item 14

The test story was 61,415 bytes and 3,003 lines. It starts with `VAR coins = 3` and a divert, followed by 500 knots with two choices each. The edit alternated the initial value between 3 and 4. Times are local Luau CLI medians in milliseconds. They exclude drawing the widget in Studio.

| Operation | Samples | Median (ms) |
| --- | ---: | ---: |
| Translated tree-sitter, parse from scratch | 5 | 1699.30 |
| Translated tree-sitter, one-byte edit | 9 | 73.29 |
| Stage 3 parser, lines and declarations | 9 | 4.62 |
| Stage 3 compiler, full story | 7 | 28.67 |
| Editor scanner and symbol index, first pass | 11 | 9.04 |
| Editor scanner and symbol index, one-byte edit | 11 | 0.42 |

For the translation, compile [tree-sitter 0.27.2](https://github.com/tree-sitter/tree-sitter/tree/v0.27.2), the pinned rhizoome parser and scanner and a wrapper with WASI clang (`-Oz`, reactor, stripped). The wrapper calls `ts_parser_parse_string`, passing the edited old tree for the incremental run. [Spider at 938a6d9](https://github.com/SovereignSatellite/Spider/tree/938a6d900b17abcf482b362e13c37811497f267a) with `-O2` translated 129,386 bytes of Wasm to 1,728,824 bytes of Luau. The harness stubbed unused WASI file and clock calls. The tree had 33,519 nodes. No highlight query was included.

The operations produce different outputs. In particular the editor scanner only colors text and finds names. A manual port of the tree-sitter runtime would also need the generated tables, scanner and query support. There is no timing for that option.

[Decision 0008](../decisions/0008-studio-plugin.md) uses the stage 3 compiler after a pause and a line scanner while typing. This keeps incomplete lines editable and avoids putting the translated runtime on the input path. No third-party grammar, translator or translated code ships with the plugin. The licence status of translated output was not resolved.
