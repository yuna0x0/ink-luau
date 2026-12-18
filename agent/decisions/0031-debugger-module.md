# 0031 A separate Studio debugger

Supersedes the debugger placement and callback requirements in [0029](0029-studio-debugging.md) and [0030](0030-starter-customization.md).

## Custom games

Like [Ink Player](https://github.com/inkle/ink-unity-integration/blob/master/Documentation/InkPlayerWindow.md), the debugger attaches to an existing session. One InkDebugger module watches one InkRoblox server. The server can serve several prompts. `Server:ObserveStory` reports changes without replacing the game's callbacks. Call `InkDebugger.refresh(player)` after changing a variable between turns. Use `InkDebugger.detach()` to disconnect and remove the inspector.

The starter links the server to an optional debugger with an ObjectValue. Removing the starter retains the library and its settings. A name collision or incompatible debugger skips that link. Gameplay can run without it.

## Studio access in v0.2.0

Confirmed 2026-12-17. Describe InkDebugger as a Studio debugger with an optional in-game panel. The server owns story state. Publishing the package does not enable live debugging.

Keep the debugger and its disabled panel template in [ServerScriptService](https://create.roblox.com/docs/reference/engine/classes/ServerScriptService). Require a running Studio server and reject sessions with a store. `Server:UsesStore()` reports the configured adapter. A game that saves through other code must isolate its test data. Off hides the client panel. Server view remains available.

The panel defaults to Off. View and Edit apply to every tester in the session. Each tester sees only their own story. The server checks every edit as described in [0029](0029-studio-debugging.md#edits). User IDs and group roles cannot bypass the Studio check.

## Why this scope

- **One source of story state.** InkRoblox runs the story on the server. The panel lets a tester inspect a choice without switching Studio views. Sending an edit back to the server lets it reject stale values and edits during a turn. A second story on the client could drift from the one deciding the next line.
- **No administrator lists.** The panel is for trusted Studio tests with disposable data. A user or group allowlist could limit who sees it, but cannot make an arbitrary variable change safe. A story may use a variable to award an item or unlock a quest. Keep the panel Off or use View when testers should not submit edits. These modes only control the panel.
- **No live access.** A game may save rewards outside InkRoblox. The debugger cannot infer which variables affect those systems. Even [Studio can access production data stores](https://create.roblox.com/docs/cloud-services/data-stores#enable-studio-access). Live diagnostics would need separate server authorization, limits on which values can be exposed or changed, and a plan for persistent effects. Start with read-only diagnostics if this becomes necessary.
- **Server installation.** The public source is available to everyone. Keeping the module in ServerScriptService prevents automatic replication of the inspector and other players’ state. The server still [validates each request](https://create.roblox.com/docs/scripting/security/client-server-boundary). [0032](0032-registry-distribution.md) explains the extra package mapping this requires.

Revisit client-local inspection if games need to debug an independent `ink.Story` running in a LocalScript. That inspector could work entirely on the client without adding a route to server state.

## Library management

Install, configure and restore the debugger separately from InkRoblox. On update, keep the mode and reconnect place references. Stage changed parent and child scripts separately so Undo restores both. Verify older builds by release fingerprint before offering Update. The first release has no predecessor. Test this path with a temporary successor build.

## Distribution

[0032](0032-registry-distribution.md) covers the Studio model and registry packages. The [Rojo project](../../debugger.project.json) defines the child scripts, disabled panel and attributes.
