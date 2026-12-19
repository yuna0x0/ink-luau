---
title: Rojo 与其他编辑器
description: 将 ink 文件保存在磁盘上，用其他编辑器编辑，再用 Rojo 构建到地点中。
sidebar:
  order: 6
---
编辑器的项目是 `ServerStorage > InkStories` 中的一个文件夹。[Rojo](https://rojo.space) 项目可以用文件构建出同样的文件夹，这样就可以在其他编辑器中编写故事。

## 文件

```text
default.project.json
main.ink.json
story/main.ink
story/chapter.ink
```

请将一个故事的 ink 文件放在同一个文件夹中。`INCLUDE chapter.ink` 按名称查找文件。

请将文件保存为 UTF-8。行尾可以是 LF 或 CRLF，文件开头的字节顺序标记（BOM）也可以接受。Rojo 会拒绝使用其他编码的文本文件。

## 项目文件

```json
{
	"name": "story",
	"syncRules": [
		{ "pattern": "*.ink", "use": "text", "suffix": "" },
		{ "pattern": "*.ink.json", "use": "text", "suffix": ".ink.json" }
	],
	"tree": {
		"$className": "DataModel",
		"ServerStorage": {
			"InkStories": {
				"$className": "Folder",
				"$attributes": { "InkStoriesRoot": true },
				"Story": {
					"$className": "Folder",
					"$attributes": { "InkProject": true, "InkProjectVersion": 1, "InkMain": "main.ink" },
					"Sources": { "$path": "story" },
					"Compiled": { "$path": "main.ink.json" }
				}
			}
		}
	}
}
```

- `"suffix": ""` 会在每个文件的名称中保留 `.ink`。如果不设置，Rojo 会把对象命名为 `main` 和 `chapter`，编辑器就无法打开项目。
- `InkMain` 是主文件的名称。
- `Compiled` 是游戏运行的故事。没有这一项时，地点中只有 ink 文件：请在编辑器中打开项目，然后选择“**将项目保存到地点**”来构建故事。

## 构建

```sh
ink-luau compile -o main.ink.json story/main.ink
rojo build -o game.rbxl
```

第一个命令的说明见[命令行](../../guides/command-line/)。文件更改后，请再次运行这两个命令。

在 Studio 的编辑器中保存的故事会更改地点，不会更改文件。

## 实时同步

```sh
rojo serve
```

在 Studio 中连接 Rojo 插件。保存到文件的更改会同步到地点，编辑器中已打开的项目也会随之更新。编辑器中尚未保存的文本会保留。如果同一个文件在编辑器和磁盘上都有更改，编辑器会将你的文本保留为本地草稿。

项目打开期间，编辑器还会在这类更改之后将新版本写入 `Compiled`，Studio 可以将其作为一个步骤撤销。该版本由已保存的文件生成。编辑器中未保存的文本不包含在内。无法编译的文件不会改动已保存的版本。要关闭此行为，请在编辑器设置中取消勾选“**外部更改后重新构建**”。

状态“**文件已保存，游戏仍使用上一版**”表示 `Compiled` 比 ink 文件旧。请再次运行编译命令。如果项目文件中没有 `Compiled` 这一项，请选择“**将项目保存到地点**”。

Rojo 连接时，会用文件覆盖编辑器保存的内容。想保留的更改请在文件中进行。如果项目文件中有 `Compiled` 这一项，它也会被覆盖。
