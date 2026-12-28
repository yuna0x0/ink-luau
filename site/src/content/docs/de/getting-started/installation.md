---
title: Installation
description: Füge ink-luau zu einem Roblox-Spiel oder einem Luau-Projekt hinzu.
sidebar:
  order: 2
---

[Sprich mit deinem ersten NPC](../../roblox/studio-plugin/#talk-to-your-first-npc)

Um Geschichten in Studio zu schreiben und zu testen, [installiere den Editor](../../roblox/studio-plugin/#install) aus dem Roblox Creator Store oder verwende eine lokale Kopie.

- [ink-Modul (ink.rbxm)](https://github.com/yuna0x0/ink-luau/releases/download/v0.2.2/ink.rbxm)
- [InkRoblox, mit dem ink-Modul (InkRoblox.rbxm)](https://github.com/yuna0x0/ink-luau/releases/download/v0.2.2/InkRoblox.rbxm)
- [Studio-Plugin (InkStudio.rbxm)](https://github.com/yuna0x0/ink-luau/releases/download/inkstudio-v0.5.3/InkStudio.rbxm)
- [The Last Ferry (Ferry.rbxl)](https://github.com/yuna0x0/ink-luau/raw/main/example/Ferry.rbxl)

## Mehrspieler-Dialoge

Wähle einen Paketmanager. InkRoblox installiert ink mit. Ändere Paketversionen in den Projektdateien. InkStudio lässt diese Kopien unverändert.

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

Nutze diese Importe in eigenen Skripten. Die Vorlage verwendet das Studio-Modell.

```luau
local packages = game:GetService("ReplicatedStorage"):WaitForChild("Packages")
local InkRoblox = require(packages:WaitForChild("InkRoblox"))
local Server, Stories, Interaction = InkRoblox.Server, InkRoblox.Stories, InkRoblox.Interaction
local Client, DialogueView = InkRoblox.Client, InkRoblox.DialogueView
```

[InkRoblox API](../../reference/server/)

<details>
<summary>Optionaler Studio-Debugger</summary>

Lege InkDebugger unter ServerScriptService ab. Verwende nur Testdaten.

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

## Compiler und Laufzeit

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

## Luau, Lune und andere

Kopiere den Ordner `modules/ink/src` in dein Projekt und nenne ihn `ink`:

```luau
local ink = require("./ink")
```

## Roblox

Die Modelle werden mit [Rojo](https://rojo.space) gebaut. [Rokit](https://github.com/rojo-rbx/rokit) installiert es zusammen mit den anderen Werkzeugen des Repositorys:

```sh
rokit install
```

| Modell | Befehl | Ort |
| --- | --- | --- |
| ink-Modul | `rojo build default.project.json -o ink.rbxm` | `ReplicatedStorage` |
| InkRoblox, mit dem ink-Modul | `rojo build roblox.project.json -o InkRoblox.rbxm` | `ReplicatedStorage` |
| Studio-Plugin | `rojo build plugin.project.json -o InkStudio.rbxm` | Der lokale Plugins-Ordner von Studio |

```luau
local ink = require(game:GetService("ReplicatedStorage").ink)
```

In einem Rojo-Projekt kannst du auch einen `$path` auf den Ordner `modules/ink/src` zeigen lassen.

## roblox-ts

[npm](https://www.npmjs.com/package/@rbxts/ink)

```sh
npm install @rbxts/ink
```

Siehe [roblox-ts](../../roblox/roblox-ts/).
