# 0026 Public APIs and reference navigation

2026-12-17. Extends [the library manager](0021-place-setup.md).

## Boundaries

- `ink` exposes the portable compiler, runtime and format checks. Its roblox-ts declarations describe that module. A version check does not validate content.
- `InkRoblox` is a folder. Require the individual modules. The client checks a choice and an optional turn ID for UI feedback. The server still [validates the request](https://create.roblox.com/docs/scripting/security/client-server-boundary) and owns progression. Reading dialogue view state has no effect on a turn.
- The editor and tools share discovery through `Stories`. The editor requires its own bundled code. Never execute scripts from an inspected project. List and locate return stored instances. Inspect returns a detached summary. Local drafts, open buffers and write commands have no scripting endpoint.
- `Stories.read` keeps the previous successful build available after a failed edit. `Stories.tryRead` checks the current build and reports storage errors separately. The [plugin actions](https://create.roblox.com/docs/reference/engine/classes/PluginAction) are Studio shortcut targets.
- Preserve instance identity for installed upgrades. [Library updates](0027-library-updates.md) supersedes the previous reconstruction of earlier source trees.

## Documentation

Keep existing page URLs. A [Starlight sidebar](https://starlight.astro.build/guides/sidebar/) and the overview share a module list. The Studio page reads action names from the plugin translations. The Lune link opens the existing command guide. API pages generated from source comments use the English fallback.

Build the site and run its tests. Check for ungrouped pages, missing functions, TypeScript declarations, localized links, shortcut names and heading IDs. Verify library version changes in a disposable Studio place.
