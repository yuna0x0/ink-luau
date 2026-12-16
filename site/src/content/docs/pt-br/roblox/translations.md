---
title: Traduções
description: Traduza linhas e escolhas com as tabelas de localização do Roblox.
sidebar:
  order: 4
---

## Marcar os textos

Dê uma chave a uma linha ou a uma escolha com a tag `loc` e passe as variáveis dela com `arg`:

```ink
You have {coins} coins. # loc: purse # arg coins: {coins}
* [Goodbye. # loc: bye]
```

## Coletar os textos

[Compile a história](../../guides/command-line/) e depois grave uma tabela:

```sh
lune run tools/lune/strings story.ink.json strings.csv
```

Uma variável é um `{name}` na tabela, e uma tradução pode colocá-la em outro lugar da frase. Adicione uma coluna para cada idioma e importe o arquivo como uma `LocalizationTable` no Studio. Execute o comando novamente depois de alterar a história: ele mantém as traduções.

## Mostrar os textos

No cliente, passe `translate` para a [caixa de diálogo](../dialogue/):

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

`getTranslator` usa o idioma do jogador local e espera até que as tabelas sejam carregadas. Um texto sem chave ou sem tradução é mostrado como está na história.
