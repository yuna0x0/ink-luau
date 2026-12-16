---
title: Compilar uma história
description: Compile código-fonte ink, trate os erros e inclua outros arquivos.
sidebar:
  order: 1
---

```luau
local compiler = ink.Compiler.new(source, { sourceFilename = "ferry.ink" })
local story = assert(compiler:Compile())
local json = story:ToJson()
```

`Compile` retorna uma [`Story`](../../reference/story/) pronta para ser executada. `ToJson` retorna a história compilada no formato do compilador oficial, para que outros runtimes do ink possam carregá-la.

Todas as opções estão na [referência da API](../../reference/compiler/#compileroptions).

## Erros e avisos

Sem uma função de tratamento de erros, um erro no código-fonte gera um erro do Luau. Com um `errorHandler`, as mensagens vão para essa função, e `Compile` retorna `nil` depois de um erro:

```luau
local compiler = ink.Compiler.new(source, {
	sourceFilename = "ferry.ink",
	errorHandler = function(message, severity)
		print(message) -- ERROR: 'ferry.ink' line 4: ...
	end,
})
```

A gravidade é `"Error"`, `"Warning"` ou, para uma linha `TODO:`, `"Author"`. O compilador para no primeiro erro.

## Incluir outros arquivos

A biblioteca não lê arquivos. Para `INCLUDE`, passe um `fileHandler` com dois métodos:

```luau
local files = {
	["main.ink"] = "INCLUDE shop.ink\n-> shop",
	["shop.ink"] = "=== shop ===\nThe shop is closed.\n-> END",
}

local compiler = ink.Compiler.new(files["main.ink"], {
	sourceFilename = "main.ink",
	fileHandler = {
		-- Converte o nome depois de INCLUDE em um caminho ou chave
		ResolveInkFilename = function(_, name)
			return name
		end,
		LoadInkFileContents = function(_, key)
			return files[key]
		end,
	},
})
```

O [comando `compile`](../command-line/#compile) e o [plugin do Studio](../../roblox/studio-plugin/) fazem isso por você.

## Contar todas as visitas

A história compilada só conta as visitas aos knots e stitches cuja contagem a história usa. Defina `countAllVisits = true` se o jogo lê contagens com [`VisitCountAtPathString`](../../reference/story-state/#visitcountatpathstring).
