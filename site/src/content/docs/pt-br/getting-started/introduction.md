---
title: Introdução
description: O que são o ink e o ink-luau, e o que você precisa para o seu projeto.
sidebar:
  order: 1
---

O [ink](https://www.inklestudios.com/ink/) é uma linguagem de script da inkle para histórias com escolhas. Uma história é um arquivo de texto que também contém suas ramificações, variáveis e lógica:

```ink
The last ferry of the day waits at the pier.
* [Go aboard] You step onto the deck.
* [Wait] The ferry leaves without you.
- -> END
```

O ink-luau é um port do compilador e do runtime do ink para Luau, feito pela comunidade. O jogo pede à história a próxima linha e as escolhas atuais, e decide como mostrá-las.

## O que usar

| Você quer | Use |
| --- | --- |
| Executar uma história em qualquer programa Luau | O [módulo ink](../../guides/play/) |
| Escrever histórias no Roblox Studio | O [plugin do Studio](../../roblox/studio-plugin/) |
| Executar conversas em um jogo do Roblox | [InkRoblox](../../roblox/games/), que contém o módulo ink |
| Escrever o jogo em TypeScript | O [pacote npm](../../roblox/roblox-ts/) |
| Compilar histórias na linha de comando | Os [comandos do Lune](../../guides/command-line/) |

## Compatibilidade

- O port corresponde ao ink 1.2.1 mais um commit ([`4011b8c`](https://github.com/inkle/ink/commit/4011b8c0a01828c61dd2331613c1038a3a5f294b)).
- Histórias compiladas pelo inklecate ou pelo Inky podem ser carregadas se o formato delas for da versão 18 à 21.
- Os dados salvos usam o formato do runtime oficial, versão 10.
- O módulo ink usa apenas a biblioteca padrão do Luau. Ele é testado no Roblox Studio, no Lune e na linha de comando do Luau.

## Próximos passos

- [Instale](../installation/) a biblioteca e depois [crie uma primeira história](../first-story/).
- Não conhece o ink? Faça o [tour pelo ink](../tour/) ou abra o [playground](../../playground/).
