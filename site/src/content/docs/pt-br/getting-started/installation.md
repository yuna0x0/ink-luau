---
title: Instalação
description: Adicione o ink-luau a um jogo do Roblox ou a um projeto Luau.
sidebar:
  order: 2
---

O projeto ainda não tem nenhuma versão publicada, por isso é instalado a partir de uma cópia do [repositório](https://github.com/yuna0x0/ink-luau).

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

Consulte [roblox-ts](../../roblox/roblox-ts/).
