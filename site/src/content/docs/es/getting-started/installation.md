---
title: Instalación
description: Añade ink-luau a un juego de Roblox o a un proyecto de Luau.
sidebar:
  order: 2
---

[Habla con tu primer NPC](../../roblox/studio-plugin/#talk-to-your-first-npc)

Para escribir y probar historias en Studio, [instala el editor](../../roblox/studio-plugin/#install) desde Roblox Creator Store o usa una copia local.

- [Módulo ink (ink.rbxm)](https://github.com/yuna0x0/ink-luau/releases/download/v0.2.2/ink.rbxm)
- [InkRoblox, con el módulo ink (InkRoblox.rbxm)](https://github.com/yuna0x0/ink-luau/releases/download/v0.2.2/InkRoblox.rbxm)
- [Plugin de Studio (InkStudio.rbxm)](https://github.com/yuna0x0/ink-luau/releases/download/inkstudio-v0.5.4/InkStudio.rbxm)
- [The Last Ferry (Ferry.rbxl)](https://github.com/yuna0x0/ink-luau/raw/main/example/Ferry.rbxl)

## Diálogos multijugador

Elige un gestor de paquetes. InkRoblox instala ink automáticamente. Cambia las versiones en los archivos del proyecto. InkStudio no modifica estas copias.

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

Usa estas importaciones en tus scripts. La plantilla usa el modelo de Studio.

```luau
local packages = game:GetService("ReplicatedStorage"):WaitForChild("Packages")
local InkRoblox = require(packages:WaitForChild("InkRoblox"))
local Server, Stories, Interaction = InkRoblox.Server, InkRoblox.Stories, InkRoblox.Interaction
local Client, DialogueView = InkRoblox.Client, InkRoblox.DialogueView
```

[InkRoblox API](../../reference/server/)

<details>
<summary>Depurador opcional de Studio</summary>

Coloca InkDebugger en ServerScriptService. Usa solo datos de prueba.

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

## Compilador y entorno de ejecución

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

## Luau, Lune y otros

Copia la carpeta `modules/ink/src` en tu proyecto y llámala `ink`:

```luau
local ink = require("./ink")
```

## Roblox

Los modelos se generan con [Rojo](https://rojo.space), que [Rokit](https://github.com/rojo-rbx/rokit) instala junto con las demás herramientas del repositorio:

```sh
rokit install
```

| Modelo | Comando | Ubicación |
| --- | --- | --- |
| Módulo ink | `rojo build default.project.json -o ink.rbxm` | `ReplicatedStorage` |
| InkRoblox, con el módulo ink | `rojo build roblox.project.json -o InkRoblox.rbxm` | `ReplicatedStorage` |
| Plugin de Studio | `rojo build plugin.project.json -o InkStudio.rbxm` | La carpeta local Plugins de Studio |

```luau
local ink = require(game:GetService("ReplicatedStorage").ink)
```

En un proyecto de Rojo, también puedes apuntar un `$path` a la carpeta `modules/ink/src`.

## roblox-ts

[npm](https://www.npmjs.com/package/@rbxts/ink)

```sh
npm install @rbxts/ink
```

Consulta [roblox-ts](../../roblox/roblox-ts/).
