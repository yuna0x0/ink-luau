---
title: Instalação
description: Adicione o ink-luau a um jogo do Roblox ou a um projeto Luau.
sidebar:
  order: 2
---

[Fale com seu primeiro NPC](../../roblox/studio-plugin/#talk-to-your-first-npc)

Para escrever e testar histórias no Studio, [instale o editor](../../roblox/studio-plugin/#install) pela Roblox Creator Store ou use uma cópia local.

- [Módulo ink (ink.rbxm)](https://github.com/yuna0x0/ink-luau/releases/download/v0.2.2/ink.rbxm)
- [InkRoblox, com o módulo ink (InkRoblox.rbxm)](https://github.com/yuna0x0/ink-luau/releases/download/v0.2.2/InkRoblox.rbxm)
- [Plugin do Studio (InkStudio.rbxm)](https://github.com/yuna0x0/ink-luau/releases/download/inkstudio-v0.5.3/InkStudio.rbxm)
- [The Last Ferry (Ferry.rbxl)](https://github.com/yuna0x0/ink-luau/raw/main/example/Ferry.rbxl)

## Diálogo multijogador

Escolha um gerenciador de pacotes. InkRoblox também instala ink. Altere as versões nos arquivos do projeto. O InkStudio não modifica essas cópias.

<details>
<summary>Wally</summary>

```toml
[dependencies]
InkRoblox = "yuna0x0/ink-roblox@0.2.2"
```

```sh
wally install
```

`Packages` → `ReplicatedStorage.Packages`

</details>

<details>
<summary>pesde</summary>

[Rojo](https://docs.pesde.dev/guides/roblox/) → `pesde init` → `roblox` → `pesde/scripts_rojo`

```sh
pesde add yuna0x0/ink_roblox --alias InkRoblox
pesde install
```

`roblox_packages` → `ReplicatedStorage.Packages`

</details>

[npm (roblox-ts)](../../roblox/roblox-ts/)

Use estas importações em seus scripts. O modelo inicial usa a versão do Studio.

```luau
local packages = game:GetService("ReplicatedStorage"):WaitForChild("Packages")
local InkRoblox = require(packages:WaitForChild("InkRoblox"))
local Server, Stories, Interaction = InkRoblox.Server, InkRoblox.Stories, InkRoblox.Interaction
local Client, DialogueView = InkRoblox.Client, InkRoblox.DialogueView
```

[InkRoblox API](../../reference/server/)

<details>
<summary>Depurador opcional do Studio</summary>

Coloque InkDebugger em ServerScriptService. Use apenas dados de teste.

**Studio**

[InkDebugger.rbxm](https://github.com/yuna0x0/ink-luau/releases/download/v0.2.2/InkDebugger.rbxm) → `ServerScriptService`

**Wally**

```toml
[server-dependencies]
InkDebugger = "yuna0x0/ink-debugger@0.2.2"
```

```sh
wally install
```

`ServerPackages` → `ServerScriptService.ServerPackages`

**pesde**

```sh
pesde add yuna0x0/ink_debugger --target roblox_server --alias InkDebugger
pesde install
```

`roblox_server_packages` → `ServerScriptService.ServerPackages`

```luau
if game:GetService("RunService"):IsStudio() then
    local scripts = game:GetService("ServerScriptService")
    local InkDebugger = require(scripts.ServerPackages.InkDebugger)
    InkDebugger.attach(server, "View")
end
```

[InkDebugger API](../../reference/ink-debugger/)

</details>

## Compilador e ambiente de execução

[Wally](https://wally.run/package/yuna0x0/ink)

```toml
[dependencies]
ink = "yuna0x0/ink@0.2.2"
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

Copie a pasta `modules/ink/src` para o seu projeto e dê a ela o nome `ink`:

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

Em um projeto Rojo, você também pode apontar um `$path` para a pasta `modules/ink/src`.

## roblox-ts

[npm](https://www.npmjs.com/package/@rbxts/ink)

```sh
npm install @rbxts/ink
```

Consulte [roblox-ts](../../roblox/roblox-ts/).
