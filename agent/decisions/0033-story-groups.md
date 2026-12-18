# 0033. One story per project, one group per dialogue server

Accepted for 0.2.0.

## Story boundaries

A project has an entry file and can include other ink files. The compiler combines the reachable files into one story. Each player has one set of globals, visits and choices for that story. Give two NPCs separate knots in the same project when they share progress. The Captain and Clerk in The Last Ferry share the ticket this way.

Use separate projects when both NPCs need independent progress. They can each declare `VAR reply`. An ink flow would still share globals and visits, so a flow cannot provide that separation. The starter resets a finished story for replay. In a custom game the game code decides when to call `ResetState`.

- [Combining files in ink](https://github.com/inkle/ink/blob/4011b8c0a01828c61dd2331613c1038a3a5f294b/Documentation/WritingWithInk.md#script-files-can-be-combined)
- [Running multiple flows](https://github.com/inkle/ink/blob/4011b8c0a01828c61dd2331613c1038a3a5f294b/Documentation/RunningYourInk.md#multiple-parallel-flows-beta) and [upstream flow state](https://github.com/inkle/ink/blob/4011b8c0a01828c61dd2331613c1038a3a5f294b/ink-engine-runtime/StoryState.cs#L467-L518)
- [Upstream reset](https://github.com/inkle/ink/blob/4011b8c0a01828c61dd2331613c1038a3a5f294b/ink-engine-runtime/Story.cs#L303-L349)

## Studio and Explorer

Keep projects as siblings in a single folder directly under ServerStorage. Use the existing InkStories name by default. A folder with the boolean attribute `InkStoriesRoot` set to true can be renamed. Discovery examines only direct children. Reject multiple candidates or a candidate of the wrong class. Scripts with a direct reference can still read an individual compiled project.

A group records which projects the game runs together. Moving files to a second hierarchy would change saved paths and give folder placement an execution side effect. The starter keeps its original Project and NPC references for Main. Each additional child of `InkDialogue/StoryLinks` stores a stable ID and [ObjectValue](https://create.roblox.com/docs/reference/engine/classes/ObjectValue) references to the saved project and the prompt. Renaming a project preserves its ID. Unlinking removes the binding and leaves the project and character intact. Keep custom server scripts under game control.

## Server and debugger

Keep `Server.new` and `InkDebugger.attach` supported. They match the single-story workflow, its save format and its existing Explorer layout. Use `Server.group` with an explicit map of stories for multiple independent stories. Each member exposes the existing Server methods. Initialize only registered stories, before making the group available. This uses memory proportional to the number of registered stories per player.

Use one foreground conversation per player. Allocate turn IDs across the group so a late choice cannot select an option in another story. Keep story selection on the server. Studio's `attachGroup` mirrors each live story under its ID and player, with one panel following the conversation. A client edit applies only to its own current panel revision. Keep Studio and store checks on the server. See [0031](0031-debugger-module.md), [Ink Player tethering](https://github.com/inkle/ink-unity-integration/blob/master/Documentation/InkPlayerWindow.md#tethering) and [Roblox client-server guidance](https://create.roblox.com/docs/scripting/security/client-server-boundary).

## Saved progress

Both pinned C# ink and Luau loaded a save into a different story with compatible paths in the comparison. [Upstream save data](https://github.com/inkle/ink/blob/4011b8c0a01828c61dd2331613c1038a3a5f294b/ink-engine-runtime/StoryState.cs#L654-L700) does not establish project identity. Keep the ink payload interoperable. Add the ID and save version in the InkRoblox record.

Use one player key, lock and update for the group. The combined data must fit [Roblox limits](https://create.roblox.com/docs/cloud-services/data-stores/error-codes-and-limits). This follows the [data store guidance](https://create.roblox.com/docs/cloud-services/data-stores/best-practices) for related player data. Games with separate persistence can omit the store and supply their own strategy.

A new ID starts fresh. Never recycle an ID. Reject missing definitions, mismatched IDs or incompatible versions before exposing any session. Preserve the original data on failure. To adopt a single-story save, set `legacyStory` to its known owner and keep that ID stable. Back up data first. A successful group write changes the outer format. Older single-story code cannot read it. Bumping `saveVersion` blocks incompatible records until game code migrates them.
