# 0029 Inspecting the dialogue starter in Studio

[0031](0031-debugger-module.md) supersedes the original placement in the starter. InkDebugger exposes each ready story under `ServerScriptService > InkDebugger > Debug` during [local playtesting](https://create.roblox.com/docs/studio/testing-modes). Select a player's variable in Server view to change its Value. Turn, Choices and Talking are attributes on the player's folder. [ServerScriptService](https://create.roblox.com/docs/reference/engine/classes/ServerScriptService) keeps these objects on the server.

## Optional panel

InkStudio saves Off, View or Edit on the InkDebugger module in one Studio history recording. Off is the default and affects only the panel. View and Edit show each tester their own story. The panel starts collapsed. A single field editor needs neither the general interface components in [Iris](https://sirmallard.github.io/Iris/docs/getting_started) nor a [Cmdr](https://eryn.io/Cmdr/docs/security/) command registry.

Story state uses a disclosure button, property rows and separate turn and choice counters. Long names sit above the value. Measure wrapped text at the available width and scroll the rows, keeping the title visible. Give focused fields a visible outline and show the Enter hint while editing. Use a neutral Read-only label. Follow the [Studio Properties window](https://create.roblox.com/docs/studio/properties) for property names and values and the [accessibility guidelines](https://create.roblox.com/docs/production/publishing/accessibility) for contrast, text sizing and color.

Let testers collapse the panel or [drag its title](https://create.roblox.com/docs/ui/ui-drag-detectors) out of the way. Keep it inside the viewport. A new choice should leave an open panel in place so testers can watch a variable change across turns. The [Roblox MicroProfiler](https://create.roblox.com/docs/performance-optimization/microprofiler/modes) lets testers hide its overlay. [Unity Ingame Debug Console](https://github.com/yasirkula/UnityIngameDebugConsole) offers a movable minimized control.

InkDebugger checks [IsStudio](https://create.roblox.com/docs/reference/engine/classes/RunService#IsStudio) on the server. The inspector requires a running Studio server and no story store. The client also checks Studio. The disabled panel template stays on the server until the server grants a tester access. A hosted server where IsStudio is false never starts the inspector. This includes [hosted Team Test servers](https://devforum.roblox.com/t/runservice-page-should-clarify-that-isstudio-returns-false-for-team-test-servers/2640912/2). No group or user list grants access outside Studio.

## Edits

- Check [the sender, mode, revision, variable, type, value and request rate on the server](https://create.roblox.com/docs/scripting/security/client-server-boundary). Reject edits during a turn. Disconnect and remove the panel when the tester leaves.
- Accept booleans, finite numbers in range and short single-line UTF-8 strings. Other values are read-only. Use Enter for text and number edits.
- Use `Server:CanEditVariables(player)` immediately before changing `story.variablesState`. The next read sees the edit. Existing lines and choices stay as they were.
- The starter resets finished stories. A stored story does not get an inspector. Studio can access [live data stores](https://create.roblox.com/docs/cloud-services/data-stores) if API access is enabled, so the Studio check alone is insufficient.

Run `lune run tools/lune/check-debug` and `lune run tools/lune/check-sessions`. Verify all three modes with a fresh starter in Studio.
