---
title: 将故事连接到游戏
description: 从故事调用游戏，以及从游戏读取或更改故事。
sidebar:
  order: 3
---

| 目的 | 使用 |
| --- | --- |
| 从故事调用游戏 | [外部函数](#external-functions) |
| 指定一行文本的呈现方式 | [标签](#tags) |
| 共享值 | [变量](#variables) |
| 向故事查询信息 | [故事的函数](#functions-of-the-story) |

## 外部函数

在故事中声明函数。ink 中的同名函数是它的后备函数，用于没有游戏的场合，例如预览：

```ink
EXTERNAL give(item)

* [Take the key]
	~ give("Key")
	You take the key.
- -> END

=== function give(item)
~ return
```

在第一次调用 `Continue` 之前，绑定 Luau 函数：

```luau
story:BindExternalFunction("give", function(item)
	table.insert(backpack, item)
end)
```

函数会直接收到参数，并且可以返回数字、文本、布尔值或列表。函数不应 yield（挂起），因为此时故事正执行到一个步骤的中途。

### 没有副作用的函数

故事会比显示的那一行稍微提前执行，以判断接下来的文本是否属于同一行。默认情况下，外部函数不会被提前调用。如果函数只返回值，请将 `true` 作为最后一个参数传入。这样函数就可能被提前调用，也可能被调用多次：

```luau
story:BindExternalFunction("coins", function()
	return player.coins
end, true)
```

只要函数会更改游戏，就请使用默认设置。

### 后备函数

设置 `story.allowExternalFunctionFallbacks = true` 后，所有未绑定的函数都会改用 ink 函数。否则，缺少函数时，第一次调用 `Continue` 就会报错。

## 标签

`currentTags` 包含当前行的标签，`choice.tags` 包含选项的标签，`globalTags` 则包含故事开头的标签。标签是没有固定格式的文本。常见的形式是名称加上值：

```ink
The door opens. # sound: door # speaker: Narrator
```

```luau
for _, tag in story.currentTags do
	local key, value = string.match(tag, "^(%w+): (.*)$")
	if key == "sound" then
		playSound(value)
	end
end
```

标签可以包含故事中的值，例如 `# mood: {mood}`。

## 变量

```luau
story.variablesState.health = 10
print(story.variablesState.health)

story:ObserveVariable("health", function(name, value)
	updateHealthBar(value)
end)
```

只有故事用 `VAR` 或 `LIST` 声明的变量才能设置或观察。观察函数会在 `Continue` 之后调用一次，并收到最后的值。

## 故事的函数

```luau
local result, text = story:EvaluateFunction("price", "sword")
```

这会调用故事中的 `=== function price(item)`。第二个值是函数输出的文本。

## 安全性

- 故事只能调用游戏绑定的函数。运行时不会执行故事或存档中的代码，也不会按名称查找全局变量。
- 如果函数会造成持久的影响，请检查它的参数，就像检查其他输入一样。
- 在多人游戏中，请在服务器上运行故事。参见 [Roblox 游戏](../../roblox/games/)。
