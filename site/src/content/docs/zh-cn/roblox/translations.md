---
title: 翻译
description: 使用 Roblox 本地化表翻译文本和选项。
sidebar:
  order: 4
---

## 标记文本

使用标签 `loc` 为一行文本或一个选项指定键，并使用 `arg` 传入其中的变量：

```ink
You have {coins} coins. # loc: purse # arg coins: {coins}
* [Goodbye. # loc: bye]
```

## 收集文本

[编译故事](../../guides/command-line/)，然后生成表格：

```sh
lune run tools/lune/strings story.ink.json strings.csv
```

变量在表格中写作 `{name}`，翻译时可以放在句子中的其他位置。为每种语言添加一列，然后在 Studio 中将文件导入为 `LocalizationTable`。故事更改后，请再次运行这个命令，翻译会保留下来。

查看 [The Last Ferry 的翻译表](https://github.com/yuna0x0/ink-luau/blob/main/example/strings.csv)，了解 15 种语言的译文如何使用硬币数量和乘船次数这两个参数。

示例还用 `ui.talk`、`ui.captain` 和 `ui.clerk` 翻译交互提示。通过 `DialogueView` 的 `translateSpeaker` 选项，对话框上方会显示相同的角色名称。播放动画时仍使用原来的 `speaker` 标签。

## 显示翻译

在客户端，将 `translate` 传给[对话框](../dialogue/)：

```luau
local Localisation = require(InkRoblox.Localisation)
local translator = Localisation.getTranslator()

DialogueView.new({
	parent = playerGui,
	onChoose = choose,
	translate = function(item)
		return Localisation.translate(translator, item)
	end,
})
```

`getTranslator` 使用本地玩家的语言，并等待表格加载完成。没有键或没有翻译的文本，会按照故事中的原文显示。

在 Studio 中打开 **Test > Player Emulator**，勾选 **Enable Test Profile**，设置 **Locale** 后再开始测试。切换语言后，请停止测试再重新开始。
