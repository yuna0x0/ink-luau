# ink-luau

A community-made port of [ink](https://github.com/inkle/ink), inkle's narrative scripting language, to Luau, for Roblox and for standalone Luau runtimes, with a Roblox Studio plugin. The name and the notices it requires are in `agent/decisions/0002-name.md`.

Start every task by reading `agent/README.md`. In the maintainer's workspace, then read the local `agent/HANDOFF.md`, `agent/TRACKER.md` and `agent/MEMORY.md`.

- Scope: the ink runtime, the ink compiler, a Studio plugin, a Roblox integration layer, the languages of the plugin and a documentation site, in that order.
- `modules/ink/src/` uses only the Luau standard library and runs in Roblox, Lune and the Luau CLI (`agent/decisions/0003-any-luau-runtime.md`).
- Keep launch artwork, recordings, listing copy, post drafts, upload helpers and release planning local. Keep the buildable example, documentation images, branding and Motion Canvas source in Git.
- Before changing versions, bundles, release workflows or downloads, read [0036](agent/decisions/0036-component-versioning.md). Version InkStudio and the starter independently. Only the four registry modules share the root version.
- Every public member has a comment in the source. The API reference of the site is generated from them.
- For any InkStudio UI change, follow the [editor design rules](agent/rules/editor-ui.md). Verify the interaction and review the resulting layout in Studio.
- Every feature that keeps [user input history](agent/rules/user-input-history.md) must let users clear it, even when it exists only in memory. Give separate histories such as Find and Replace independent clear actions.
- Reference source: `inkle/ink` at the commit in `agent/knowledge/upstream.md`. Port from the C# source, and check behaviour against the official compiler and runtime.
- Licences: read `agent/rules/sources.md` before opening or copying third-party code.
- Writing: English, no em-dashes, neutral wording, nothing that identifies a person. The README is for users only. Internals go in `agent/` or here.
- Commits follow the owner's global instructions: their identity, no AI attribution lines. Commit, push, publish or create a remote only when the owner asks.
- No Codeberg repository or mirror for this project.
- State what was and was not verified. Record decisions in `agent/decisions/` and each session in `agent/worklog/YYYY-MM-DD.md`.
