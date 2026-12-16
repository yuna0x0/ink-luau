---
title: Plugin do Studio
description: Escreva, visualize e salve histórias ink no Roblox Studio.
sidebar:
  order: 1
---

## Instalar

1. Gere o plugin com `rojo build plugin.project.json -o InkStudio.rbxm`.
2. Copie `InkStudio.rbxm` para a pasta local Plugins do Studio e reinicie o Studio.
3. No modo de edição, abra **ink** na barra de ferramentas Plugins.

## Escrever uma história

- Experimente o exemplo, clique em **Novo** para criar uma história ou em **Importar** para selecionar arquivos `.ink` em UTF-8. Selecione juntos o arquivo principal e todos os arquivos que ele inclui. Os nomes de arquivo não podem se repetir, mesmo em pastas diferentes.
- O plugin começa com `main.ink`, se houver. Caso contrário, começa com o primeiro arquivo. Para mudar isso, selecione uma aba e clique em **Tornar principal**.
- As abas são os arquivos abertos. **×** fecha uma aba, e o arquivo continua no projeto. O botão de lista antes das abas mostra todos os arquivos do projeto. Abra um arquivo ali ou clique em **Renomear** ou **Excluir**. Um clique duplo em uma aba também renomeia o arquivo. Um arquivo excluído sai do place quando você salva.
- **+** adiciona um arquivo, com a linha `INCLUDE` dele no arquivo principal. Renomear ou excluir um arquivo também altera as linhas que o incluem. O arquivo principal não pode ser excluído.
- Clique em uma sugestão para inseri-la e em uma mensagem na parte inferior para ir até a linha dela. A linha e a coluna do cursor ficam no canto inferior.

## Prévia

A prévia é atualizada após uma pausa na digitação e mantém as escolhas feitas até o momento.

- **Jogar** permite escolher um knot ou stitch para começar.
- **Voltar** retorna a uma escolha anterior.
- **Estado** mostra as variáveis.

A prévia não tem as funções do jogo. Uma função `EXTERNAL` usa a [função alternativa em ink](../../guides/game/#external-functions).

## Salvar

Clique em **Salvar** depois que a história for compilada e, em seguida, salve o place (lugar) no Studio. Até lá, as alterações ficam apenas na memória. Os arquivos que você importou não são alterados.

O projeto fica no Explorer, em `ServerStorage.InkStories`. Clique duas vezes em um dos arquivos dele para abri-lo no editor ink. Os arquivos são module scripts sem código, por isso o Studio pode pedir que você permita que o plugin adicione scripts. Para abrir o editor com uma tecla, defina uma para **Abrir o editor ink** em **File > Customize Shortcuts**.

## Usar a história em um jogo

`Stories.read` retorna a história compilada de um projeto, para [`Server`](../games/) ou para `ink.Story.new`:

```luau
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local Stories = require(ReplicatedStorage.InkRoblox.Stories)
local json = Stories.read(ServerStorage.InkStories.main)
```

## Idioma

O plugin usa o idioma do Studio (**File > Studio Settings**, **Language**): alemão, inglês, espanhol, francês, indonésio, italiano, japonês, coreano, polonês, português do Brasil, tailandês, turco, vietnamita, e chinês simplificado e tradicional. Com outros idiomas, ele aparece em inglês. Reinicie o Studio depois de uma mudança. As mensagens do compilador do ink são em inglês.
