# 0022 Interrupted dialogue and player saves

2026-12-17. Changes the example inventory and save behavior described in [0009](0009-roblox-layer.md).

## Conversation lifetime

[Roblox's dialogue tutorial](https://devforum.roblox.com/t/how-to-use-the-dialogue-editor-plugin/47940) distinguishes approaching an NPC from moving too far away to continue. [Roblox security guidance](https://create.roblox.com/docs/scripting/security/client-server-boundary) requires server checks for prompts and client input. Bind an anchored or server-owned prompt. Check range, character, health, lock ownership and the active choice on the server. Closing the view never requires a client acknowledgement.

Walking away or dying closes the UI. [Yarn Spinner's cancellation guidance](https://yarnspinner.dev/docs/unity/05-connecting-to-your-game/08-async-and-cancellation/) distinguishes closing dialogue from undoing the effects of commands. Allow the current ink line to settle when stopping. Do not rebuild the story on an ordinary exit. A waiting choice can be resumed, or the game can start at a named knot. On disconnect, save the last complete turn without running new game actions. Games must handle repeat calls safely for effects outside the story.

The client also closes the final line on [death](https://create.roblox.com/docs/reference/engine/classes/Humanoid#Died) or [character removal](https://create.roblox.com/docs/reference/engine/classes/Player#CharacterRemoving). A completed turn can remain visible after the server has finished it.

Keep reset enabled. The starter can temporarily disable the standard [Reset button](https://create.roblox.com/docs/reference/engine/classes/StarterGui#SetCore) with `DisableResetDuringDialogue`. Leave this off for custom handlers. In Studio, GetCore returned true both for the standard button and for a BindableEvent. The starter never changes [automatic spawning](https://create.roblox.com/docs/reference/engine/classes/Players#CharacterAutoLoads).

## Save lifetime

Use a fresh owner per visit, including a rejoin to the same server. Cancel abandoned loads, pause interaction before a lease expires and serialize saves. Release the lock on the final write. Shutdown waits for in-flight loads and releases. Preserve unknown state formats. See [Roblox player data guidance](https://create.roblox.com/docs/cloud-services/data-stores/player-data-purchasing), [ProfileStore session lifetime](https://madstudioroblox.github.io/ProfileStore/tutorial/) and [ink story state](https://github.com/inkle/ink/blob/master/Documentation/RunningYourInk.md).

The Ferry keeps ticket ownership, balance and trip count in one story save. The backpack and leaderboard reflect completed turns. The next trip starts with five coins after boarding. The starter is temporary by default. It writes no data store until a game provides one.

`lune run tools/lune/check-sessions` exercises the server with a controllable scheduler and store. A hard server crash or sustained storage outage can still lose progress since the last successful write.
