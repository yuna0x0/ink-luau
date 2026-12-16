---
title: 运行故事
description: 读取文本和选项、保存进度，并让游戏保持流畅。
sidebar:
  order: 2
---

```luau
local story = ink.Story.new(json)

while story.canContinue do
	local line = story:Continue()
	print(line, story.currentTags)
end
for _, choice in story.currentChoices do
	print(choice.index, choice.text, choice.tags)
end
story:ChooseChoiceIndex(1)
```

名称与 C# 运行时相同，因此 inkle 的 [Running your ink](https://github.com/inkle/ink/blob/master/Documentation/RunningYourInk.md) 也适用。

## 与 C# 的区别

- 第一个选项的索引是 1。存档保留 C# 的编号，因此在两边都能使用。
- `onError` 等事件是字段，各自存放一个函数。
- Luau 的整数值会成为 ink 的整数。参见[数字和列表](../values/)。
- `EvaluateFunction` 返回结果和输出的文本。

## 处理错误

设置 `onError` 可以接收故事的错误和警告。没有设置时，`Continue` 会将它们作为 Luau 错误抛出。

```luau
story.onError = function(message, errorType)
	warn(errorType, message)
end
```

发生 `"Error"` 之后，故事当前的 flow 会停止。发生 `"Warning"` 之后，故事会继续。

## 从 knot 开始

`ChoosePathString` 会前往某个 knot 或 stitch。其余实参会传给它的形参：

```luau
story:ChoosePathString("shop.counter")
story:ChoosePathString("greet", true, "Mira")
```

## 保存和加载

`story.state` 是玩家的进度：

```luau
local saved = story.state:ToJson()

local story = ink.Story.new(json)
story.state:LoadJson(saved)
```

存档包含变量、访问次数、flow 和当前的选项，但不包含故事本身。无效的存档会抛出错误，状态则保持不变。

:::caution
请只加载从你自己的存储中读取的存档。存档可以设置故事中的任何变量。
:::

## 限制时间

故事可能包含耗时的计算，或者无限循环。`ContinueAsync` 会在指定的毫秒数之后停止，并在下次调用时继续处理同一行：

```luau
-- 每帧执行一次
if story.canContinue then
	story:ContinueAsync(4)
	if story.asyncContinueComplete then
		print(story.currentText)
	end
end
```

在这一行完成之前，`canContinue` 会一直为 true。

## flow

flow 是同一个故事中各自独立的位置，并共享故事的变量，例如同时进行的两段对话：

```luau
story:SwitchFlow("radio")
story:ChoosePathString("radio_news")
print(story:Continue())
story:SwitchToDefaultFlow()
```
