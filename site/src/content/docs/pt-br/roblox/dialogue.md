---
title: Caixa de diálogo
description: Mostre turnos com DialogueView e adicione sons, animações e câmeras.
sidebar:
  order: 3
---

`DialogueView` mostra as linhas de um turno uma após a outra e depois as escolhas. Funciona com mouse, toque, teclado e controle, e se adapta a celulares, tablets, computadores e TVs. Copie o módulo e altere-o para combinar com o seu jogo.

![Uma conversa com um capitão em um jogo do Roblox, com três escolhas](~/assets/screenshots/game.webp)

![A mesma conversa em um celular](~/assets/screenshots/game-phone.webp)

## Personagens que falam

Uma tag mostra um nome acima do texto:

```ink
The ferry leaves soon. # speaker: Captain
```

## Sons, animações e a câmera

`onLine` recebe cada linha com suas tags quando ela aparece, e `onType` cada caractere:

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

`onType` não é chamado para o restante de uma linha que o jogador completa, nem com movimento reduzido, em que o texto aparece de uma vez.

## Sem servidor

A interface não depende de `Server` nem de `Client`. Uma história executada no cliente pode mostrar suas linhas com a mesma forma de turno:

```luau
view:Show({
	id = 1,
	lines = { { text = "Hello!", tags = { "speaker: Captain" } } },
	choices = { { index = 1, text = "Hi.", tags = {} } },
})
```

Execute uma história no cliente somente se ela não tiver efeitos duradouros, porque os jogadores podem alterar o que o cliente deles faz.

Todas as opções e métodos estão na [referência da API](../../reference/dialogue-view/).
