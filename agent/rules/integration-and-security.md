# Connecting stories to a game, and security

Requested by the owner on 2026-12-16. The design of the Roblox layer is in [0009](../decisions/0009-roblox-layer.md).

## How a story reaches the game

ink's own mechanisms are used, and no new syntax is added to ink:

| Mechanism | For |
| --- | --- |
| `EXTERNAL` functions, bound with `story:BindExternalFunction` | Calling game code, with or without a return value |
| Tags (`# anim: wave`) | Presentation that belongs to a line or a choice: animation, sound, camera, speaker |
| `story:ObserveVariable`, `story.variablesState` | Following and changing story variables |
| `story:ChoosePathString`, `story:EvaluateFunction` | Starting a conversation or asking the story something |

The runtime in `src/` knows nothing of Roblox. A Roblox module outside `src/` can provide ready-made bindings and tag handlers on top of these.

## Rules

- A story only reaches what the game binds to it, by name. No binding gives a story general access: no `loadstring`, no `require` by name, no reading or setting arbitrary instance properties, no remote event by name.
- The runtime never turns story or save data into code, and never uses it to look up globals.
- `lookaheadSafe` stays false by default, because the runtime can run ahead of the line that is shown. Functions with side effects must not be called during lookahead.
- In multiplayer games, anything with a lasting effect (currency, items, quests, saves) is run by a story on the server. A client sends the number of its turn and a choice index, and nothing else. The server checks that both are integers, that the turn is the current one, that the choice is offered now, that it is that player's conversation, and how often requests arrive.
- A client is sent the text, tags and choices of its current turn, not the compiled story or the saved state, unless the game chooses to run the story on the client.
- Saves are loaded from the server's own storage. A save that came from a client is untrusted input, because it can set any variable.
- Malformed JSON causes an error and leaves the story as it was before.
- Text that a player typed has to go through Roblox text filtering before other players see it. This includes player text that reaches the output through a story variable.
- Rich text: values that come from players are escaped before they are shown in a label with `RichText` on.
- A story can loop forever. The Roblox layer runs stories with a time limit per frame (`ContinueAsync`).
