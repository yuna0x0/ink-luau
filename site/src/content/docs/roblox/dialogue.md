---
title: Dialogue box
description: Show turns with DialogueView, and add sounds, animations and cameras.
sidebar:
  order: 3
---

`DialogueView` shows the lines of a turn one after the other, then its choices. It works with mouse, touch, keyboard and gamepad, and fits phones, tablets, computers and TVs. Copy the module and change it to fit your game.

![A conversation with a captain in a Roblox game, with three choices](~/assets/screenshots/game.webp)

![The same conversation on a phone](~/assets/screenshots/game-phone.webp)

## Speakers

A tag shows a name above the text:

```ink
The ferry leaves soon. # speaker: Captain
```

## Sounds, animations and the camera

`onLine` gets every line with its tags when it appears, and `onType` every character:

```luau
DialogueView.new({
	parent = playerGui,
	onChoose = choose,
	onLine = function(line)
		for _, tag in line.tags do
			local name = string.match(tag, "^anim: (.*)$")
			if name then
				playAnimation(name)
			end
		end
	end,
	onType = function(line, character)
		if character ~= " " then
			typingSound:Play()
		end
	end,
})
```

`onType` is not called for the rest of a line that the player completes, or with reduced motion, where the text appears at once.

## Without a server

The view does not depend on `Server` and `Client`. A story that runs on the client can show its lines with the same form of turn:

```luau
view:Show({
	id = 1,
	lines = { { text = "Hello!", tags = { "speaker: Captain" } } },
	choices = { { index = 1, text = "Hi.", tags = {} } },
})
```

Run a story on the client only if it has no lasting effects, because players can change what their client does.

All options and methods are in the [API reference](../../reference/dialogue-view/).
