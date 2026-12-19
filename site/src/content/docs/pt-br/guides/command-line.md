---
title: Linha de comando
description: Compile histórias e colete textos para tradução com o Lune.
sidebar:
  order: 5
---

**Em um projeto Lune**

```sh
pesde add yuna0x0/ink_cli --target lune --dev --alias ink-luau
pesde install
ink-luau compile -o story.json story.ink
ink-luau strings story.json strings.csv
```

O repositório tem dois comandos para o [Lune](https://lune-org.github.io/docs). Execute-os na pasta do repositório depois de `rokit install`.

## compile

Compila um arquivo ink para JSON.

```sh
lune run tools/lune/compile ferry.ink
lune run tools/lune/compile -c -o story.json ferry.ink
```

| Opção | Significado |
| --- | --- |
| `-o PATH` | O arquivo de saída. Padrão: o nome do arquivo de entrada com `.json` acrescentado |
| `-c`, `--count-all-visits` | Conta as visitas a todos os knots, stitches, escolhas e gathers |

`INCLUDE` é relativo à pasta do arquivo principal e não pode sair dela.

Os arquivos-fonte são UTF-8. Os finais de linha podem ser LF ou CRLF, e uma marca de ordem de bytes (BOM) no início é aceita. O compilador também lê arquivos UTF-16 e UTF-32 com marca de ordem de bytes, inclusive os carregados com `INCLUDE`.

## strings

Coleta os textos de uma história compilada em uma tabela para a localização do Roblox.

```sh
lune run tools/lune/strings story.ink.json strings.csv
```

Execute-o novamente depois de alterar a história: ele mantém as traduções do arquivo. Consulte [Traduções](../../roblox/translations/).
