---
title: 第一个故事
description: 编译故事、打印每一行文本，并作出选择。
sidebar:
  order: 3
---

这个程序会编译一个故事，并运行到结束。它每次都选择第一个选项。

```luau
local ink = require("./ink")

local source = [[
VAR coins = 5
The ferry is here. A ticket is 3 coins.
* [Buy a ticket]
	~ coins -= 3
	You have {coins} coins left.
* [Wait] You stay on the pier.
- -> END
]]

-- 源代码无效时会抛出错误
local story = assert(ink.Compiler.new(source):Compile())

while true do
	while story.canContinue do
		print(story:Continue())
	end
	if #story.currentChoices == 0 then
		break
	end
	for _, choice in story.currentChoices do
		print(choice.index, choice.text)
	end
	story:ChooseChoiceIndex(1)
end
```

输出结果如下：

```
The ferry is here. A ticket is 3 coins.

1	Buy a ticket
2	Wait
You have 2 coins left.
```

所有故事都用这个循环运行：

1. 当 [`canContinue`](../../reference/story/#cancontinue) 为 true 时，[`Continue`](../../reference/story/#continue) 返回下一行文本，末尾带有换行符。
2. 然后，[`currentChoices`](../../reference/story/#currentchoices) 包含玩家的选项。如果没有任何选项，故事就结束了。
3. [`ChooseChoiceIndex`](../../reference/story/#choosechoiceindex) 作出选择，之后故事就能继续。

## 只编译一次

游戏发布时，通常附带编译后的故事，而不是源代码。`story:ToJson()` 返回编译后的故事，[`compile` 命令](../../guides/command-line/)则会把它写入文件：

```luau
local story = ink.Story.new(json)
```

接下来，参见如何[将故事连接到游戏](../../guides/game/)，或如何在 [Roblox 游戏](../../roblox/games/)中为每个玩家运行故事。
