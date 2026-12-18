---
title: Preparação e testes
description: Obtenha as ferramentas, execute os testes e verifique uma alteração.
sidebar:
  order: 1
---

```sh
git clone https://github.com/yuna0x0/ink-luau
cd ink-luau
rokit install
```

O [Rokit](https://github.com/rojo-rbx/rokit) instala as ferramentas nas versões indicadas em `rokit.toml`.

## Executar os testes

Os mesmos testes são executados em três ambientes:

```sh
lune run tests/run
luau tests/run.luau
rojo build test.project.json -o test.rbxl
```

Abra `test.rbxl` no Roblox Studio, pressione Run e leia a janela Output.

| Teste | Como executar |
| --- | --- |
| Servidor, clientes e dados salvos | Gere `tests/multiplayer` como um place (lugar) e `tests/multiplayer/plugin.project.json` como um plugin local, e depois abra o place no Studio |
| Wally, pesde, npm | `python3 tools/check-packages.py` (Python 3.11+) |
| roblox-ts | `pnpm install --frozen-lockfile` e `pnpm test:roblox-ts`, e depois execute `build/ink-roblox-ts.rbxl` no Studio |
| Cobertura | `lune run tools/lune/coverage` |

## Verificar uma alteração

```sh
stylua --check modules tests tools/lune plugin example starter site/src
selene modules/ink/src tests tools/lune modules/cli/src plugin/core modules/roblox/src/core
luau-lsp analyze --platform standard --ignore "tests/roblox*.luau" --ignore "tests/multiplayer/**" --ignore "tests/registry/**" modules/ink/src tests plugin/core modules/roblox/src/core
```

A CI executa essas verificações, os testes no Lune e no Luau, e a geração de todos os modelos e places. Ela não executa o Roblox Studio, portanto informe no pull request o que você verificou nele.

## Arquivos das versões no GitHub

Nas versões conjuntas posteriores à `v0.2.0`, confira os seis arquivos antes de publicar.

- `ink.rbxm`, `InkRoblox.rbxm`, `InkDebugger.rbxm`
- `LICENSE`, `THIRD-PARTY-NOTICES.md`, `SHA256SUMS`

O InkStudio é distribuído separadamente. Obtenha a CLI pelo pesde e o exemplo Ferry na branch `main`.

## Convenções

- `modules/ink/src` usa apenas a biblioteca padrão do Luau.
- O comportamento segue o compilador e o runtime oficiais. Se eles diferirem da documentação da inkle, o programa decide.
- Se você alterar a API pública, altere também `modules/*/index.d.ts`. Cada membro público precisa de um comentário, porque a referência da API é gerada a partir deles.
- Leia `agent/rules/sources.md` antes de copiar ou portar código de outro projeto.
