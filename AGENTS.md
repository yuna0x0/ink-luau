# ink-luau

A community-made port of [ink](https://github.com/inkle/ink), inkle's narrative scripting language, to Luau, for Roblox and for standalone Luau runtimes, with a Roblox Studio plugin. The name and the notices it requires are in `agent/decisions/0002-name.md`.

Start every task by reading `agent/README.md`.

- Scope: the ink runtime, the ink compiler, a Studio plugin, a Roblox integration layer, the languages of the plugin and a documentation site, in that order.
- `src/` uses only the Luau standard library and runs in Roblox, Lune and the Luau CLI (`agent/decisions/0003-any-luau-runtime.md`).
- Every public member has a comment in the source. The API reference of the site is generated from them.
- Reference source: `inkle/ink` at the commit in `agent/knowledge/upstream.md`. Port from the C# source, and check behaviour against the official compiler and runtime.
- Licences: read `agent/rules/sources.md` before opening or copying third-party code.
- Writing: English, no em-dashes, neutral wording, nothing that identifies a person. The README is for users only; internals go in `agent/` or here.
- Commits follow the owner's global instructions: their identity, no AI attribution lines. Commit, push, publish or create a remote only when the owner asks.
- No Codeberg repository or mirror for this project.
- State what was and was not verified. Record decisions in `agent/decisions/` and keep session notes local.
