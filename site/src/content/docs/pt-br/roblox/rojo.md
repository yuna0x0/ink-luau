---
title: Rojo e outros editores
description: Mantenha os arquivos ink no disco, edite-os em outro editor e construa-os em um lugar com o Rojo.
sidebar:
  order: 6
---
Um projeto do editor é uma pasta em `ServerStorage > InkStories`. Um projeto do [Rojo](https://rojo.space) pode construir a mesma pasta a partir de arquivos, para que você possa escrever a história em outro editor.

## Arquivos

```text
default.project.json
main.ink.json
story/main.ink
story/chapter.ink
```

Mantenha os arquivos ink de uma história em uma única pasta. `INCLUDE chapter.ink` encontra um arquivo pelo nome.

Salve os arquivos em UTF-8. Os finais de linha podem ser LF ou CRLF, e uma marca de ordem de bytes (BOM) no início é aceita. O Rojo recusa um arquivo de texto em outra codificação.

## Arquivo de projeto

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

- `"suffix": ""` mantém `.ink` no nome de cada arquivo. Sem ele, o Rojo nomeia os objetos `main` e `chapter`, e o editor não consegue abrir o projeto.
- `InkMain` é o nome do arquivo principal.
- `Compiled` é a história que o jogo executa. Sem essa entrada, o lugar tem apenas os arquivos ink: abra o projeto no editor e escolha **Salvar projeto no lugar** para construir a história.

## Construção

```sh
ink-luau compile -o main.ink.json story/main.ink
rojo build -o game.rbxl
```

O primeiro comando está descrito em [Linha de comando](../../guides/command-line/). Execute os dois novamente depois de alterar os arquivos.

Uma história salva pelo editor no Studio altera o lugar e não os arquivos.

## Sincronização ao vivo

```sh
rojo serve
```

Conecte o plugin do Rojo no Studio. Uma alteração salva em um arquivo chega ao lugar, e um projeto aberto no editor a acompanha. O texto que você não salvou no editor é mantido. Se o mesmo arquivo mudou no editor e no disco, o editor mantém seu texto como rascunho local.

Enquanto o projeto está aberto, o editor também grava uma versão nova em `Compiled` depois de uma alteração assim, como uma etapa que o Studio pode desfazer. A versão é criada a partir dos arquivos salvos. O texto não salvo no editor não faz parte dela. Arquivos que não compilam deixam a versão salva como está. Para desativar, desmarque **Reconstruir após mudanças externas** nas configurações do editor.

O status **Salvo. O jogo usa a versão anterior.** significa que `Compiled` é mais antigo que os arquivos ink. Execute o comando de compilação novamente. Se o arquivo de projeto não tiver a entrada `Compiled`, escolha **Salvar projeto no lugar**.

Quando o Rojo se conecta, ele grava os arquivos por cima do que o editor salvou. Faça nos arquivos as alterações que você quer manter. Isso inclui `Compiled` quando o arquivo de projeto tem uma entrada para ele.
