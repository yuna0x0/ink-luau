---
title: ストーリーをコンパイルする
description: ink ソースをコンパイルし、エラーを処理して、ほかのファイルを取り込みます。
sidebar:
  order: 1
---

```luau
local compiler = ink.Compiler.new(source, { sourceFilename = "ferry.ink" })
local story = assert(compiler:Compile())
local json = story:ToJson()
```

`Compile` は、すぐにプレイできる [`Story`](../../reference/story/) を返します。`ToJson` は、コンパイル済みのストーリーを公式コンパイラの形式で返します。そのため、ほかの ink ランタイムでも読み込めます。

すべてのオプションは [API リファレンス](../../reference/compiler/#compileroptions)にあります。

## エラーと警告

ハンドラがない場合、ソースのエラーは Luau のエラーとして発生します。`errorHandler` を渡すと、メッセージはそこに送られ、エラーがあれば `Compile` は `nil` を返します。

```luau
local compiler = ink.Compiler.new(source, {
	sourceFilename = "ferry.ink",
	errorHandler = function(message, severity)
		print(message) -- ERROR: 'ferry.ink' line 4: ...
	end,
})
```

重大度は `"Error"`、`"Warning"`、または `TODO:` の行を示す `"Author"` です。コンパイラは最初のエラーで停止します。

## ほかのファイルを取り込む

ライブラリ自体はファイルを読み込みません。`INCLUDE` を使うには、2 つのメソッドを持つ `fileHandler` を渡します。

```luau
local files = {
	["main.ink"] = "INCLUDE shop.ink\n-> shop",
	["shop.ink"] = "=== shop ===\nThe shop is closed.\n-> END",
}

local compiler = ink.Compiler.new(files["main.ink"], {
	sourceFilename = "main.ink",
	fileHandler = {
		-- INCLUDE の後の名前をパスまたはキーに変換します
		ResolveInkFilename = function(_, name)
			return name
		end,
		LoadInkFileContents = function(_, key)
			return files[key]
		end,
	},
})
```

[`compile` コマンド](../command-line/#compile)と [Studio プラグイン](../../roblox/studio-plugin/)では、この処理が自動で行われます。

## すべての訪問回数を数える

コンパイル済みのストーリーが訪問回数を数えるのは、ストーリー内で回数を使っている knot と stitch だけです。ゲームが [`VisitCountAtPathString`](../../reference/story-state/#visitcountatpathstring) で回数を読み取る場合は、`countAllVisits = true` を設定してください。
