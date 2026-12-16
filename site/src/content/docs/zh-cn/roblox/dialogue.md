---
title: 对话框
description: 使用 DialogueView 显示回合，并添加音效、动画和镜头。
sidebar:
  order: 3
---

`DialogueView` 逐行显示一个回合的文本，然后显示选项。它支持鼠标、触摸、键盘和手柄，也能适配手机、平板电脑、电脑和电视的屏幕。你可以复制这个模块，再根据游戏的需要修改。

![Roblox 游戏中与船长的对话，有三个选项](~/assets/screenshots/game.webp)

![手机上的同一段对话](~/assets/screenshots/game-phone.webp)

## 说话者

标签可以在文本上方显示名称：

```ink
The ferry leaves soon. # speaker: Captain
```

## 音效、动画和镜头

每一行出现时，`onLine` 会收到该行文本和它的标签。每个字符出现时，`onType` 会收到该字符：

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

如果玩家让一行文本直接显示完毕，其余字符不会调用 `onType`。启用减弱动态效果时，文本会一次全部出现，也不会调用 `onType`。

## 不使用服务器

这个视图不依赖 `Server` 和 `Client`。在客户端运行的故事，也可以用相同格式的回合显示文本：

```luau
view:Show({
	id = 1,
	lines = { { text = "Hello!", tags = { "speaker: Captain" } } },
	choices = { { index = 1, text = "Hi.", tags = {} } },
})
```

只有在故事不会造成持久的影响时，才在客户端运行故事，因为玩家可以改变自己客户端的行为。

所有选项和方法都列在 [API 参考](../../reference/dialogue-view/)中。
