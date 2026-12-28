---
title: Instalacja
description: Dodaj ink-luau do gry Roblox lub do projektu Luau.
sidebar:
  order: 2
---

[Porozmawiaj z pierwszym NPC](../../roblox/studio-plugin/#talk-to-your-first-npc)

Aby pisać i testować historie w Studio, [zainstaluj edytor](../../roblox/studio-plugin/#install) z Roblox Creator Store lub użyj lokalnej kopii.

- [Moduł ink (ink.rbxm)](https://github.com/yuna0x0/ink-luau/releases/download/v0.2.2/ink.rbxm)
- [InkRoblox, z modułem ink (InkRoblox.rbxm)](https://github.com/yuna0x0/ink-luau/releases/download/v0.2.2/InkRoblox.rbxm)
- [Wtyczka do Studio (InkStudio.rbxm)](https://github.com/yuna0x0/ink-luau/releases/download/inkstudio-v0.5.4/InkStudio.rbxm)
- [The Last Ferry (Ferry.rbxl)](https://github.com/yuna0x0/ink-luau/raw/main/example/Ferry.rbxl)

## Dialogi wieloosobowe

Wybierz jeden menedżer pakietów. InkRoblox zainstaluje też ink. Zmień wersje w plikach projektu. InkStudio nie modyfikuje tych kopii.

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

We własnych skryptach użyj poniższych importów. Szablon korzysta z modelu Studio.

```luau
local packages = game:GetService("ReplicatedStorage"):WaitForChild("Packages")
local InkRoblox = require(packages:WaitForChild("InkRoblox"))
local Server, Stories, Interaction = InkRoblox.Server, InkRoblox.Stories, InkRoblox.Interaction
local Client, DialogueView = InkRoblox.Client, InkRoblox.DialogueView
```

[InkRoblox API](../../reference/server/)

<details>
<summary>Opcjonalny debugger Studio</summary>

Umieść InkDebugger w ServerScriptService. Używaj tylko danych testowych.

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

## Kompilator i środowisko uruchomieniowe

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

## Luau, Lune i inne

Skopiuj folder `modules/ink/src` do swojego projektu i nazwij go `ink`:

```luau
local ink = require("./ink")
```

## Roblox

Modele buduje się za pomocą narzędzia [Rojo](https://rojo.space), które [Rokit](https://github.com/rojo-rbx/rokit) instaluje razem z innymi narzędziami repozytorium:

```sh
rokit install
```

| Model | Polecenie | Miejsce docelowe |
| --- | --- | --- |
| Moduł ink | `rojo build default.project.json -o ink.rbxm` | `ReplicatedStorage` |
| InkRoblox, z modułem ink | `rojo build roblox.project.json -o InkRoblox.rbxm` | `ReplicatedStorage` |
| Wtyczka do Studio | `rojo build plugin.project.json -o InkStudio.rbxm` | Lokalny folder Plugins w Studio |

```luau
local ink = require(game:GetService("ReplicatedStorage").ink)
```

W projekcie Rojo możesz też ustawić `$path` na folder `modules/ink/src`.

## roblox-ts

[npm](https://www.npmjs.com/package/@rbxts/ink)

```sh
npm install @rbxts/ink
```

Zobacz [roblox-ts](../../roblox/roblox-ts/).
