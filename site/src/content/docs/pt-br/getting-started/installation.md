---
title: Instalação
description: Adicione o ink-luau a um jogo do Roblox ou a um projeto Luau.
sidebar:
  order: 2
---

Para escrever e testar histórias no Studio, [instale o editor](../../roblox/studio-plugin/#install) pela Roblox Creator Store ou use uma cópia local. Para o compilador, o ambiente de execução e os módulos do jogo, comece com uma cópia do [repositório](https://github.com/yuna0x0/ink-luau).

[ink.rbxm](https://github.com/yuna0x0/ink-luau/releases/download/v0.1.0/ink.rbxm) | [InkRoblox.rbxm](https://github.com/yuna0x0/ink-luau/releases/download/v0.1.0/InkRoblox.rbxm) | [InkStudio.rbxm](https://github.com/yuna0x0/ink-luau/releases/download/v0.1.0/InkStudio.rbxm) | [Ferry.rbxl](https://github.com/yuna0x0/ink-luau/releases/download/v0.1.0/Ferry.rbxl)

## Compilador e ambiente de execução

[Wally](https://wally.run/package/yuna0x0/ink)

```toml
[dependencies]
ink = "yuna0x0/ink@0.1.0"
```

```sh
wally install
```

[pesde](https://pesde.dev/packages/yuna0x0/ink)

```sh
pesde add yuna0x0/ink
pesde install
```

## Luau, Lune e outros

Copie a pasta `src` para o seu projeto e dê a ela o nome `ink`:

```luau
local ink = require("./ink")
```

## Roblox

Os modelos são gerados com o [Rojo](https://rojo.space), que o [Rokit](https://github.com/rojo-rbx/rokit) instala junto com as outras ferramentas do repositório:

```sh
rokit install
```

| Modelo | Comando | Local |
| --- | --- | --- |
| Módulo ink | `rojo build default.project.json -o ink.rbxm` | `ReplicatedStorage` |
| InkRoblox, com o módulo ink | `rojo build roblox.project.json -o InkRoblox.rbxm` | `ReplicatedStorage` |
| Plugin do Studio | `rojo build plugin.project.json -o InkStudio.rbxm` | A pasta local Plugins do Studio |

```luau
local ink = require(game:GetService("ReplicatedStorage").ink)
```

Em um projeto Rojo, você também pode apontar um `$path` para a pasta `src`.

## roblox-ts

[npm](https://www.npmjs.com/package/@yuna0x0/ink-luau)

```sh
npm install @yuna0x0/ink-luau
```

Consulte [roblox-ts](../../roblox/roblox-ts/).
