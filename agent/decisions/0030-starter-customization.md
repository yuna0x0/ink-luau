# 0030 Customizing the dialogue starter

The starter is a one-time copy. The game owns the scripts from then on. Offer it automatically only when the place has no detected ink content or conflicting objects. Keep manual setup available in an existing place after preflight.

[Roblox templates](https://create.roblox.com/docs/resources/templates) supply examples to customize. [Roblox packages](https://create.roblox.com/docs/projects/assets/packages) distinguish configuration attributes from content edits and skip modified copies during automatic updates. The starter is ordinary game code. It has no automatic update or repair.

## What InkStudio can check

- Discover marked scripts under the expected services. Follow the server's explicit Project and NPC references. If the default links no longer match, show the links that still resolve. A custom layout can be intentional.
- [0031](0031-debugger-module.md) moves panel settings to InkDebugger. Show a shortcut in the starter when the Debugger reference resolves to a configurable module. An object link alone cannot prove that a custom script calls the debugger.
- For [removal](0024-starter-removal.md), verify the original scripts, objects and references. A modified starter stays in the place.

## Runtime

[Ink Player](https://github.com/inkle/ink-unity-integration/blob/master/Documentation/InkPlayerWindow.md) attaches to a running story. Keep inspection tied to the story session, independent of how it starts. The [server-side inspector](0029-studio-debugging.md) stays in ServerScriptService, which [Roblox keeps separate from replicated modules](https://create.roblox.com/docs/scripting/locations).

For two speakers in one story, bind both prompts to one server with separate knot names. Call `InkDebugger.attach(server)` once for [Studio debugging](0029-studio-debugging.md). The example resets a finished story in `onEnd`. Change that behavior when progress must carry across completed conversations. A configured story store disables the inspector.
