---
title: Comparar com o ink oficial
description: Como o port é testado em relação ao compilador e ao runtime da inkle.
sidebar:
  order: 3
---

As histórias em `tests/stories` foram compiladas e executadas pelo programa oficial em C#. Os testes comparam o JSON compilado, o texto, as tags, as escolhas, os erros e os dados salvos deste port com a saída desse programa.

## Adicionar uma história

1. Adicione a `tests/stories/cases` uma pasta com um `story.ink`, como as outras.
2. Coloque uma cópia do [ink](https://github.com/inkle/ink) ao lado deste repositório, no commit indicado em `agent/knowledge/upstream.md`.
3. Com o SDK do .NET 8 ou posterior, gere novamente os resultados esperados:

   ```sh
   cd tools/reference
   dotnet build -c Release
   dotnet bin/Release/net8.0/ink-reference.dll tests ../../tests
   ```

4. Execute os testes.

## Acompanhar uma nova versão do ink

`agent/knowledge/upstream.md` indica o commit portado e contém as etapas. Em resumo: leia as alterações de `ink-engine-runtime` e `compiler` desde esse commit, porte-as, adicione histórias para o novo comportamento e gere os resultados novamente.
