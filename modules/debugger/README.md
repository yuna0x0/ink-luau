# InkDebugger

Inspect variables on an InkRoblox server in Studio. Place the package under `ServerScriptService` and call `InkDebugger.attach(server)` after creating the server.

For [roblox-ts](https://ink-luau.yuna0x0.com/roblox/roblox-ts/), install `@yuna0x0/ink-roblox-debugger` alongside `@yuna0x0/ink-roblox`. Import the debugger only from server scripts.

For independent stories, use `InkDebugger.attachGroup(group)` after `Server.group`. Explorer puts the story ID above each player. The panel follows the current conversation.

The panel starts off. Pass `"View"` or `"Edit"` as the second argument to show it for this test. Server view works in all three modes. The debugger rejects live servers and stories with an InkRoblox store. Use disposable data if your game saves progress separately.

[Installation](https://ink-luau.yuna0x0.com/getting-started/installation/) • [Debugger API](https://ink-luau.yuna0x0.com/reference/ink-debugger/)
