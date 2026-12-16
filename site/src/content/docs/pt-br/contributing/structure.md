---
title: Estrutura
description: Onde cada coisa está no repositório.
sidebar:
  order: 2
---

| Pasta | Conteúdo |
| --- | --- |
| `src` | O runtime, e o compilador em `src/compiler` |
| `roblox` | A camada do Roblox. `roblox/core` não usa as APIs do Roblox |
| `plugin` | O plugin do Studio. `plugin/core` não usa as APIs do Studio |
| `example` | O place (lugar) de exemplo |
| `place` | As configurações que todos os places compartilham |
| `tests` | Os testes, com histórias e seus resultados esperados |
| `tools` | Os comandos do Lune, o programa de referência em C# e outros scripts |
| `site` | Este site |
| `agent` | As decisões, a pesquisa e o progresso do projeto |

## Runtime e compilador

`src/init.luau` exporta a API pública.

| Módulo | Finalidade |
| --- | --- |
| `Story` | Executa o conteúdo e oferece os métodos públicos |
| `StoryState`, `CallStack`, `VariablesState`, `StatePatch` | O progresso do jogador |
| `Objects`, `Path`, `Serialisation`, `SimpleJson` | A história compilada e seu JSON |
| `NativeFunctions`, `Numbers`, `SeededRandom` | Operadores, tipos de números e números aleatórios como no .NET |
| `InkList`, `ListDefinition`, `ListDefinitions` | Listas |
| `HostValues` | Converte entre valores do Luau e do ink |
| `compiler/Parser`, `compiler/Expression`, `compiler/Source` | Leem o código-fonte ink |
| `compiler/Weave`, `compiler/Branches`, `compiler/Emitter` | Escrevem os objetos do runtime |

## Decisões

`agent/decisions` tem um registro numerado para cada decisão maior, como a API, os tipos de números, o editor e a camada do Roblox. Uma decisão que muda recebe um novo registro.
