# 0009: Roblox integration layer

Date: 2026-12-16. Stage 5, reviewed and approved by the owner on 2026-12-16.

## Parts

Build `roblox.project.json` for a model called `InkRoblox` that bundles `src/`. `roblox/core/` uses only the Luau standard library and is tested on all hosts. The rest of `roblox/` uses Roblox APIs.

| Module | Purpose |
| --- | --- |
| `Server` | One story per player, conversations, limits and saves |
| `Client` | Receives turns and sends choices |
| `DialogueView` | Sample dialogue, independent of the server |
| `Localisation` | Translates lines and choices through their tags |
| `Stories` | Reads a project saved by the Studio plugin |
| `core/Session` | Plays a story in turns, with a checkpoint before each |
| `core/Saves` | Saves with a lock per server |
| `core/Strings` | Collects the texts of a story for a translation table |
| `core/Limiter`, `core/Tags`, `core/Layout` | Request limit, tag values, dialogue sizes |

The layer is a model file for now. A Wally, pesde or npm package and roblox-ts types for it are open questions for the owner.

## Turns and requests

- A turn is all lines up to the next choices or the end. The server plays it with `ContinueAsync`, 4 ms per frame, and sends text, tags and choices. The compiled story and the state stay on the server.
- A turn stops after 2 seconds of work or 500 lines. A failed turn returns the story to its checkpoint.
- The client sends the number of the turn and the index of the choice. The number is an addition to the first version of the rule, "a choice index and nothing else": without it, a repeated or late request answers the next turn. Both are checked to be integers, for that player's open conversation.
- A player can send 5 requests per second, with 10 at once.

## Saves

- A save holds the story state and a lock with the id of the server. The lock expires after 150 seconds and is renewed every 60. The server releases it when the player leaves and in `BindToClose`.
- Saves are loaded only from the store that the game passes to the server.

## Translations

`# loc: key` names an entry of a `LocalizationTable`, and `# arg name: {value}` passes a value to it. The text of the story is used if there is no translation. `lune run tools/lune/strings story.ink.json strings.csv` collects the entries.

`GetTranslatorForPlayerAsync` fails in a place that is not published. `GetTranslatorForPlayer`, which is deprecated, is the fallback there.

## Example

`example.project.json` is a pier with two characters. The story asks the game for coins and for items by name: `pay`, `has`, `give` and `take`. The inventory of the game is the only record of the ticket, so the story and the game cannot disagree. Only items listed in `Items.luau` can be given. Coins and items of the example are not saved between sessions.

The camera moves to the speaker with a longer lens, black bars and a blurred background. Players are hidden on that client meanwhile. The `CharacterContext` of the player scripts is disabled until the conversation ends, so the player cannot walk or jump. With reduced motion it changes without a movement.

`onType` of the view reports each character as it appears, and the game decides what to play. `example/TypingSound.luau` plays a sound for every third letter, with a pitch for each speaker and a small random change. It uses `rbxasset://sounds/volume_slider.ogg`, which is installed with Roblox, so the example needs no uploaded audio. A completed line and reduced motion show the text at once and make no sound.

The original sound volume of 0.5 and group multiplier of 0.3 left a gain of 0.15. The owner could barely hear the dialogue. Three reusable `AudioPlayer` instances now feed a local `AudioDeviceOutput` at gain 1 using [2D audio](https://create.roblox.com/docs/audio/objects#2d-audio). The camera does not affect the level. Leave at least 50 ms between ticks so a slow frame cannot stack several at once.

## Settings of the places

`rojo build` writes only the settings that a project names. Studio gives every other setting its oldest value for compatibility: the legacy chat, lighting without shadows, immediate signals, no streaming and the former player scripts. `place/` holds the settings of a new Baseplate, and all places of this repository use it: the example, the test place, the multiplayer test and the roblox-ts test. `place/starterplayer.project.json` is separate, because the places add scripts to `StarterPlayer`.

The values come from the Baseplate of Studio 0.751 (2026-12-16). To compare them again, start a multiplayer test in a new Baseplate and in a place of this repository. Studio writes a full copy of each to `Documents/Roblox/server.rbxl`, including settings that scripts cannot read. Left out: the maximum number of players, which belongs to a published game, and the light effects of the Baseplate, because the example sets its own light.

## Dialogue view

Sizes and behaviour follow published guidance where there is any:

| Choice | Source |
| --- | --- |
| Text of 28 pixels at 1080p and at least 22, 35 at 1080p on a TV | [XAG 101](https://learn.microsoft.com/en-us/gaming/accessibility/xbox-accessibility-guidelines/101): at least 18 on a PC and 26 on a console at 1080p, double at 4K |
| About 60 Latin or 27 Chinese characters in a line | XAG 101: at most 80, or 40 for Chinese, Japanese and Korean |
| Three lines of text before the box grows | [Game Accessibility Guidelines](https://gameaccessibilityguidelines.com/?p=3272): two lines, sometimes three. They also recommend 40 characters in a line and 46 pixels at 1080p for subtitles, which this view does not follow |
| Margin of 5% on a TV | [Console guidelines](https://create.roblox.com/docs/production/publishing/console-guidelines): keep UI in the TV-safe area |
| `PreferredInput`, `ViewportDisplaySize`, button icons from `GetImageForKeyCode` | [Cross-platform](https://create.roblox.com/docs/projects/cross-platform) and [adaptive design](https://create.roblox.com/docs/production/publishing/adaptive-design) |
| `PreferredTransparency`, `ReducedMotionEnabled`, text without `TextScaled` so that the player's text size applies | [Accessibility](https://create.roblox.com/docs/production/publishing/accessibility) |

- XAG 101 asks for 18 pixels at 100 DPI on a phone, which is more than 22 Roblox pixels on most of them. The view does not meet that at the default text size. Roblox does not report the DPI to a game.
- Buttons are at least 44 pixels high. Roblox gives no number.
- A choice shows its number as a key for a keyboard, and the button of the gamepad on the selected choice. On touch it shows neither. The ▼ for the next line moves up and down, and becomes that button for a gamepad.
- The box is one button. Choices are a separate list above it, at the right, so that the character stays visible.
- React was considered and not used. `TweenService` covers the movements, and a game can copy the module without a dependency.
- RichText is off, because a line can contain what a player typed.
