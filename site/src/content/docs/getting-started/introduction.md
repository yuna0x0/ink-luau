---
title: Introduction
description: What ink and ink-luau are, and what you need for your project.
sidebar:
  order: 1
---

[ink](https://www.inklestudios.com/ink/) is a scripting language by inkle for stories with choices. A story is a text file that also holds its branches, variables and logic:

```ink
The last ferry of the day waits at the pier.
* [Go aboard] You step onto the deck.
* [Wait] The ferry leaves without you.
- -> END
```

ink-luau is a community-made port of the ink compiler and runtime to Luau. The game asks the story for its next line and the current choices, and decides how to show them.

## What to use

| You want to | Use |
| --- | --- |
| Play a story in any Luau program | The [ink module](../../guides/play/) |
| Write stories in Roblox Studio | The [Studio plugin](../../roblox/studio-plugin/) |
| Run conversations in a Roblox game | [InkRoblox](../../roblox/games/), which contains the ink module |
| Write the game in TypeScript | The [npm package](../../roblox/roblox-ts/) |
| Compile stories on the command line | The [Lune commands](../../guides/command-line/) |

## Compatibility

- The port follows ink 1.2.1 plus one commit ([`4011b8c`](https://github.com/inkle/ink/commit/4011b8c0a01828c61dd2331613c1038a3a5f294b)).
- Stories compiled by inklecate or Inky can be loaded if their format is version 18 to 21.
- Saves use the format of the official runtime, version 10.
- The ink module uses only the Luau standard library. It is tested in Roblox Studio, Lune and the Luau command line.

## Next steps

- [Install](../installation/) the library, then [make a first story](../first-story/).
- New to ink? Take the [tour of ink](../tour/) or open the [playground](../../playground/).
