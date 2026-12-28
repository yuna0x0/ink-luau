# InkRoblox

Run ink stories on the server. Bind a prompt to a conversation and use the included dialogue UI or your own choice buttons.

[Install with Wally, pesde or npm](https://ink-luau.yuna0x0.com/getting-started/installation/). Keep the package and its ink dependency in shared storage. Start the server once and connect the client from a LocalScript.

For roblox-ts, run `npm install @rbxts/ink @rbxts/ink-roblox`. [Migrate an existing npm project](https://ink-luau.yuna0x0.com/roblox/roblox-ts/#migration).

Use `Server.new` for one story, including several NPCs that share progress. Use `Server.group` for independent stories. Give each one a stable ID and attach any store to the group.

[Multiplayer guide](https://ink-luau.yuna0x0.com/roblox/games/) • [Server API](https://ink-luau.yuna0x0.com/reference/server/)
