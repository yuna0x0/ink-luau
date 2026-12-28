---
title: Installation
description: Add ink-luau to a Roblox game or to a Luau project.
sidebar:
  order: 2
---

[Talk to your first NPC](../../roblox/studio-plugin/#talk-to-your-first-npc)

To write and preview stories in Studio, [install the editor](../../roblox/studio-plugin/#install) from the Roblox Creator Store or use a local copy.

- [ink module (ink.rbxm)](https://github.com/yuna0x0/ink-luau/releases/download/v0.2.2/ink.rbxm)
- [InkRoblox, with the ink module (InkRoblox.rbxm)](https://github.com/yuna0x0/ink-luau/releases/download/v0.2.2/InkRoblox.rbxm)
- [Studio plugin (InkStudio.rbxm)](https://github.com/yuna0x0/ink-luau/releases/download/inkstudio-v0.5.3/InkStudio.rbxm)
- [The Last Ferry (Ferry.rbxl)](https://github.com/yuna0x0/ink-luau/raw/main/example/Ferry.rbxl)

## Multiplayer dialogue

Choose one package manager. InkRoblox installs ink for you. Change package versions in your project files. InkStudio leaves these copies alone.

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

Use these imports in your own scripts. The starter uses the Studio model.

```luau
local packages = game:GetService("ReplicatedStorage"):WaitForChild("Packages")
local InkRoblox = require(packages:WaitForChild("InkRoblox"))
local Server, Stories, Interaction = InkRoblox.Server, InkRoblox.Stories, InkRoblox.Interaction
local Client, DialogueView = InkRoblox.Client, InkRoblox.DialogueView
```

[InkRoblox API](../../reference/server/)

<details>
<summary>Optional Studio debugger</summary>

Keep InkDebugger under ServerScriptService. Only use it with test data.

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

## Compiler and runtime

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

## Luau, Lune and others

Copy the folder `modules/ink/src` into your project and name it `ink`:

```luau
local ink = require("./ink")
```

## Roblox

The models are built with [Rojo](https://rojo.space), which [Rokit](https://github.com/rojo-rbx/rokit) installs with the other tools of the repository:

```sh
rokit install
```

| Model | Command | Place |
| --- | --- | --- |
| ink module | `rojo build default.project.json -o ink.rbxm` | `ReplicatedStorage` |
| InkRoblox, with the ink module | `rojo build roblox.project.json -o InkRoblox.rbxm` | `ReplicatedStorage` |
| Studio plugin | `rojo build plugin.project.json -o InkStudio.rbxm` | The local Plugins folder of Studio |

```luau
local ink = require(game:GetService("ReplicatedStorage").ink)
```

In a Rojo project, you can also point a `$path` at the `modules/ink/src` folder.

## roblox-ts

[npm](https://www.npmjs.com/package/@rbxts/ink)

```sh
npm install @rbxts/ink
```

See [roblox-ts](../../roblox/roblox-ts/).
