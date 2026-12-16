---
title: Conectar uma história a um jogo
description: Chame o jogo a partir da história, e leia ou altere a história a partir do jogo.
sidebar:
  order: 3
---

| Para | Use |
| --- | --- |
| Chamar o jogo a partir da história | [Funções externas](#external-functions) |
| Indicar como uma linha é apresentada | [Tags](#tags) |
| Compartilhar valores | [Variáveis](#variables) |
| Perguntar algo à história | [Funções da história](#functions-of-the-story) |

## Funções externas

Declare a função na história. Uma função em ink com o mesmo nome é a função alternativa (fallback), para lugares onde o jogo não está presente, como uma prévia:

```ink
EXTERNAL give(item)

* [Take the key]
	~ give("Key")
	You take the key.
- -> END

=== function give(item)
~ return
```

Vincule a função do Luau antes do primeiro `Continue`:

```luau
story:BindExternalFunction("give", function(item)
	table.insert(backpack, item)
end)
```

A função recebe os argumentos diretamente e pode retornar um número, um texto, um booleano ou uma lista. Ela não deve suspender a execução (yield), porque a história está no meio de um passo.

### Funções sem efeitos

A história é executada um pouco além da linha que mostra, para descobrir se o próximo texto pertence à mesma linha. Por padrão, uma função externa não é chamada antecipadamente. Passe `true` como último argumento para uma função que apenas retorna um valor. Assim, ela pode ser chamada antes e mais de uma vez:

```luau
story:BindExternalFunction("coins", function()
	return player.coins
end, true)
```

Use o padrão para tudo o que altera o jogo.

### Funções alternativas

Defina `story.allowExternalFunctionFallbacks = true` para usar as funções em ink para tudo o que não estiver vinculado. Caso contrário, o primeiro `Continue` gera um erro se faltar uma função.

## Tags

`currentTags` contém as tags da linha atual, `choice.tags` as de uma escolha e `globalTags` as do início da história. Uma tag é um texto sem formato fixo. Um formato comum é um nome com um valor:

```ink
The door opens. # sound: door # speaker: Narrator
```

```luau
for _, tag in story.currentTags do
	local key, value = string.match(tag, "^(%w+): (.*)$")
	if key == "sound" then
		playSound(value)
	end
end
```

As tags podem conter valores da história, como `# mood: {mood}`.

## Variáveis

```luau
story.variablesState.health = 10
print(story.variablesState.health)

story:ObserveVariable("health", function(name, value)
	updateHealthBar(value)
end)
```

Só é possível definir ou observar as variáveis que a história declara com `VAR` ou `LIST`. Um observador é chamado uma vez depois de `Continue`, com o último valor.

## Funções da história

```luau
local result, text = story:EvaluateFunction("price", "sword")
```

Isso chama `=== function price(item)` da história. O segundo valor é o texto que a função imprimiu.

## Segurança

- Uma história só pode chamar as funções que o jogo vincula. O runtime não executa código de uma história nem de dados salvos, e não procura variáveis globais pelo nome.
- Verifique os argumentos de uma função que tenha um efeito duradouro, como você faz com outras entradas.
- Em um jogo multijogador, execute a história no servidor. Consulte [Jogos do Roblox](../../roblox/games/).
