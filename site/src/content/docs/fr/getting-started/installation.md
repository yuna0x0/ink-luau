---
title: Installation
description: Ajoutez ink-luau à un jeu Roblox ou à un projet Luau.
sidebar:
  order: 2
---

[Parlez à votre premier PNJ](../../roblox/studio-plugin/#talk-to-your-first-npc)

Pour écrire et tester des histoires dans Studio, [installez l’éditeur](../../roblox/studio-plugin/#install) depuis le Roblox Creator Store ou utilisez une copie locale.

- [Module ink (ink.rbxm)](https://github.com/yuna0x0/ink-luau/releases/download/v0.2.2/ink.rbxm)
- [InkRoblox, avec le module ink (InkRoblox.rbxm)](https://github.com/yuna0x0/ink-luau/releases/download/v0.2.2/InkRoblox.rbxm)
- [Plugin Studio (InkStudio.rbxm)](https://github.com/yuna0x0/ink-luau/releases/download/inkstudio-v0.5.3/InkStudio.rbxm)
- [The Last Ferry (Ferry.rbxl)](https://github.com/yuna0x0/ink-luau/raw/main/example/Ferry.rbxl)

## Dialogues multijoueurs

Choisissez un gestionnaire de paquets. InkRoblox installe aussi ink. Modifiez les versions dans les fichiers du projet. InkStudio ne touche pas à ces copies.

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

Utilisez ces imports dans vos scripts. Le modèle de départ utilise la version Studio.

```luau
local packages = game:GetService("ReplicatedStorage"):WaitForChild("Packages")
local InkRoblox = require(packages:WaitForChild("InkRoblox"))
local Server, Stories, Interaction = InkRoblox.Server, InkRoblox.Stories, InkRoblox.Interaction
local Client, DialogueView = InkRoblox.Client, InkRoblox.DialogueView
```

[InkRoblox API](../../reference/server/)

<details>
<summary>Débogueur Studio facultatif</summary>

Placez InkDebugger dans ServerScriptService. Utilisez uniquement des données de test.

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

## Compilateur et moteur d’exécution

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

## Luau, Lune et autres

Copiez le dossier `modules/ink/src` dans votre projet et nommez-le `ink` :

```luau
local ink = require("./ink")
```

## Roblox

Les modèles sont construits avec [Rojo](https://rojo.space), que [Rokit](https://github.com/rojo-rbx/rokit) installe avec les autres outils du dépôt :

```sh
rokit install
```

| Modèle | Commande | Emplacement |
| --- | --- | --- |
| Module ink | `rojo build default.project.json -o ink.rbxm` | `ReplicatedStorage` |
| InkRoblox, avec le module ink | `rojo build roblox.project.json -o InkRoblox.rbxm` | `ReplicatedStorage` |
| Plugin Studio | `rojo build plugin.project.json -o InkStudio.rbxm` | Le dossier Plugins local de Studio |

```luau
local ink = require(game:GetService("ReplicatedStorage").ink)
```

Dans un projet Rojo, vous pouvez aussi faire pointer un `$path` vers le dossier `modules/ink/src`.

## roblox-ts

[npm](https://www.npmjs.com/package/@rbxts/ink)

```sh
npm install @rbxts/ink
```

Voir [roblox-ts](../../roblox/roblox-ts/).
