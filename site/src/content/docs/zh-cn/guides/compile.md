---
title: 编译故事
description: 编译 ink 源代码、处理错误，以及包含其他文件。
sidebar:
  order: 1
---

```luau
local compiler = ink.Compiler.new(source, { sourceFilename = "ferry.ink" })
local story = assert(compiler:Compile())
local json = story:ToJson()
```

`Compile` 返回可以立即运行的 [`Story`](../../reference/story/)。`ToJson` 以官方编译器的格式返回编译后的故事，因此其他 ink 运行时也能加载。

所有选项都列在 [API 参考](../../reference/compiler/#compileroptions)中。

## 错误和警告

没有设置处理函数时，源代码中的错误会作为 Luau 错误抛出。设置 `errorHandler` 之后，消息会传给它，而 `Compile` 在出错后返回 `nil`：

```luau
local compiler = ink.Compiler.new(source, {
	sourceFilename = "ferry.ink",
	errorHandler = function(message, severity)
		print(message) -- ERROR: 'ferry.ink' line 4: ...
	end,
})
```

严重程度为 `"Error"`、`"Warning"`，或表示 `TODO:` 行的 `"Author"`。编译器会在第一个错误处停止。

## 包含其他文件

这个库不读取文件。要使用 `INCLUDE`，请传入带有两个方法的 `fileHandler`：

```luau
local files = {
	["main.ink"] = "INCLUDE shop.ink\n-> shop",
	["shop.ink"] = "=== shop ===\nThe shop is closed.\n-> END",
}

local compiler = ink.Compiler.new(files["main.ink"], {
	sourceFilename = "main.ink",
	fileHandler = {
		-- 把 INCLUDE 后面的名称转换为路径或键
		ResolveInkFilename = function(_, name)
			return name
		end,
		LoadInkFileContents = function(_, key)
			return files[key]
		end,
	},
})
```

[`compile` 命令](../command-line/#compile)和 [Studio 插件](../../roblox/studio-plugin/)会自动处理这件事。

## 统计所有访问次数

对于 knot 和 stitch，编译后的故事只统计故事中用到的访问次数。如果游戏使用 [`VisitCountAtPathString`](../../reference/story-state/#visitcountatpathstring) 读取次数，请设置 `countAllVisits = true`。
