---
title: Installazione
description: Aggiungi ink-luau a un gioco Roblox o a un progetto Luau.
sidebar:
  order: 2
---

[Parla con il tuo primo NPC](../../roblox/studio-plugin/#talk-to-your-first-npc)

Per scrivere e provare storie in Studio, [installa l’editor](../../roblox/studio-plugin/#install) dal Roblox Creator Store o usa una copia locale.

- [Modulo ink (ink.rbxm)](https://github.com/yuna0x0/ink-luau/releases/download/v0.2.2/ink.rbxm)
- [InkRoblox, con il modulo ink (InkRoblox.rbxm)](https://github.com/yuna0x0/ink-luau/releases/download/v0.2.2/InkRoblox.rbxm)
- [Plugin per Studio (InkStudio.rbxm)](https://github.com/yuna0x0/ink-luau/releases/download/inkstudio-v0.5.3/InkStudio.rbxm)
- [The Last Ferry (Ferry.rbxl)](https://github.com/yuna0x0/ink-luau/raw/main/example/Ferry.rbxl)

## Dialoghi multigiocatore

Scegli un gestore di pacchetti. InkRoblox installa anche ink. Cambia le versioni nei file del progetto. InkStudio lascia intatte queste copie.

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

Usa queste importazioni nei tuoi script. Il progetto iniziale usa il modello di Studio.

```luau
local packages = game:GetService("ReplicatedStorage"):WaitForChild("Packages")
local InkRoblox = require(packages:WaitForChild("InkRoblox"))
local Server, Stories, Interaction = InkRoblox.Server, InkRoblox.Stories, InkRoblox.Interaction
local Client, DialogueView = InkRoblox.Client, InkRoblox.DialogueView
```

[InkRoblox API](../../reference/server/)

<details>
<summary>Debugger opzionale per Studio</summary>

Metti InkDebugger in ServerScriptService. Usa solo dati di prova.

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

## Compilatore e runtime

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

## Luau, Lune e altri

Copia la cartella `modules/ink/src` nel tuo progetto e chiamala `ink`:

```luau
local ink = require("./ink")
```

## Roblox

I modelli si creano con [Rojo](https://rojo.space), che [Rokit](https://github.com/rojo-rbx/rokit) installa insieme agli altri strumenti del repository:

```sh
rokit install
```

| Modello | Comando | Posizione |
| --- | --- | --- |
| Modulo ink | `rojo build default.project.json -o ink.rbxm` | `ReplicatedStorage` |
| InkRoblox, con il modulo ink | `rojo build roblox.project.json -o InkRoblox.rbxm` | `ReplicatedStorage` |
| Plugin per Studio | `rojo build plugin.project.json -o InkStudio.rbxm` | La cartella Plugins locale di Studio |

```luau
local ink = require(game:GetService("ReplicatedStorage").ink)
```

In un progetto Rojo puoi anche far puntare un `$path` alla cartella `modules/ink/src`.

## roblox-ts

[npm](https://www.npmjs.com/package/@rbxts/ink)

```sh
npm install @rbxts/ink
```

Vedi [roblox-ts](../../roblox/roblox-ts/).
