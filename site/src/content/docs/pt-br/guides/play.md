---
title: Executar uma história
description: Leia linhas e escolhas, salve o progresso e mantenha o jogo responsivo.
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

Os nomes são os do runtime em C#, portanto [Running your ink](https://github.com/inkle/ink/blob/master/Documentation/RunningYourInk.md), da inkle, também é válido.

## Diferenças em relação ao C#

- O índice da primeira escolha é 1. Os dados salvos mantêm os números do C#, portanto funcionam em ambos os runtimes.
- Eventos como `onError` são campos que contêm uma função.
- Um número inteiro do Luau se torna um inteiro do ink. Consulte [Números e listas](../values/).
- `EvaluateFunction` retorna o resultado e o texto impresso.

## Tratar erros

Defina `onError` para receber os erros e os avisos da história. Sem essa função, `Continue` gera um erro do Luau para eles.

```luau
story.onError = function(message, errorType)
	warn(errorType, message)
end
```

Depois de um `"Error"`, o flow atual da história para. Depois de um `"Warning"`, ele continua.

## Começar em um knot

`ChoosePathString` vai para um knot ou um stitch. Os demais argumentos são passados para os parâmetros dele:

```luau
story:ChoosePathString("shop.counter")
story:ChoosePathString("greet", true, "Mira")
```

## Salvar e carregar

`story.state` é o progresso do jogador:

```luau
local saved = story.state:ToJson()

local story = ink.Story.new(json)
story.state:LoadJson(saved)
```

Os dados salvos contêm as variáveis, as contagens de visitas, os flows e as escolhas atuais, mas não a história em si. Dados salvos inválidos geram um erro e deixam o estado como estava.

:::caution
Carregue apenas dados salvos que venham do seu próprio armazenamento. Dados salvos podem definir qualquer variável da história.
:::

## Limitar o tempo

Uma história pode ter cálculos longos ou um loop sem fim. `ContinueAsync` para depois de um número de milissegundos e continua com a mesma linha na próxima chamada:

```luau
-- Uma vez por quadro
if story.canContinue then
	story:ContinueAsync(4)
	if story.asyncContinueComplete then
		print(story.currentText)
	end
end
```

`canContinue` permanece verdadeiro até que a linha esteja completa.

## Flows

Os flows (fluxos) são posições separadas na mesma história que compartilham as variáveis dela, por exemplo, duas conversas ao mesmo tempo:

```luau
story:SwitchFlow("radio")
story:ChoosePathString("radio_news")
print(story:Continue())
story:SwitchToDefaultFlow()
```
