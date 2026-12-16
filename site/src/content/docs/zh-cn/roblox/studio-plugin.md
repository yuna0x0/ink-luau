---
title: Studio 插件
description: 在 Roblox Studio 中编写、预览和保存 ink 故事。
sidebar:
  order: 1
---

## 安装

1. 使用 `rojo build plugin.project.json -o InkStudio.rbxm` 构建插件。
2. 将 `InkStudio.rbxm` 复制到 Studio 的本地 Plugins 文件夹，然后重启 Studio。
3. 在编辑模式中，从 Plugins 工具栏打开 **ink**。

## 编写故事

- 你可以试用示例、点击**新建**来创建故事，或点击**导入**来选择 UTF-8 编码的 `.ink` 文件。请一次选中主文件和它包含的所有文件。即使位于不同的文件夹，文件名也不能重复。
- 如果有 `main.ink`，插件会从它开始，否则从第一个文件开始。要更改，请选择标签页，然后点击**设为主文件**。
- 标签页就是打开的文件。**×** 会关闭标签页，文件仍保留在项目中。标签页前面的列表按钮会显示项目的所有文件。你可以在那里打开文件，或点击**重命名**或**删除**。双击标签页也可以重命名文件。保存时，已删除的文件会从地点中移除。
- **+** 会添加文件，并在主文件中加入对应的 `INCLUDE` 行。重命名或删除文件时，包含该文件的行也会随之更改。主文件不能删除。
- 点击建议即可插入。点击底部的消息，即可跳转到对应的行。光标所在的行和列显示在底部角落。

## 预览

停止输入片刻后，预览会随之更新，并保留到目前为止作出的选择。

- **试玩**可以选择要从哪个 knot 或 stitch 开始。
- **返回**会回到之前的选择。
- **状态**会显示变量。

预览中没有游戏的函数。`EXTERNAL` 函数会使用它在 [ink 中的后备函数](../../guides/game/#external-functions)。

## 保存

故事编译成功后，点击**保存**，然后在 Studio 中保存地点（place）。在此之前，更改只存在于内存中。你导入的文件不会更改。

项目位于 Explorer 的 `ServerStorage.InkStories` 下。双击其中的文件，即可在 ink 编辑器中打开。这些文件是不含代码的模块脚本，因此 Studio 可能会要求你允许插件添加脚本。要用按键打开编辑器，请在 **File > Customize Shortcuts** 中为**打开 ink 编辑器**设置按键。

## 在游戏中使用故事

`Stories.read` 返回项目中编译后的故事，可以用于 [`Server`](../games/) 或 `ink.Story.new`：

```luau
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local Stories = require(ReplicatedStorage.InkRoblox.Stories)
local json = Stories.read(ServerStorage.InkStories.main)
```

## 语言

插件使用 Studio 的语言（**File > Studio Settings** 中的 **Language**）：德语、英语、西班牙语、法语、印度尼西亚语、意大利语、日语、韩语、波兰语、巴西葡萄牙语、泰语、土耳其语、越南语，以及简体中文和繁体中文。其他语言会显示英语。更改语言后，请重启 Studio。ink 编译器的消息为英语。
