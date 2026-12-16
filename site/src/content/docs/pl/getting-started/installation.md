---
title: Instalacja
description: Dodaj ink-luau do gry Roblox lub do projektu Luau.
sidebar:
  order: 2
---

Aby pisać i testować historie w Studio, [zainstaluj edytor](../../roblox/studio-plugin/#install) z Roblox Creator Store lub użyj lokalnej kopii. Do korzystania z kompilatora, środowiska uruchomieniowego i modułów gry potrzebna jest kopia [repozytorium](https://github.com/yuna0x0/ink-luau).

[ink.rbxm](https://github.com/yuna0x0/ink-luau/releases/download/v0.1.0/ink.rbxm) | [InkRoblox.rbxm](https://github.com/yuna0x0/ink-luau/releases/download/v0.1.0/InkRoblox.rbxm) | [InkStudio.rbxm](https://github.com/yuna0x0/ink-luau/releases/download/v0.1.0/InkStudio.rbxm) | [Ferry.rbxl](https://github.com/yuna0x0/ink-luau/releases/download/v0.1.0/Ferry.rbxl)

## Kompilator i środowisko uruchomieniowe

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

## Luau, Lune i inne

Skopiuj folder `src` do swojego projektu i nazwij go `ink`:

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

W projekcie Rojo możesz też ustawić `$path` na folder `src`.

## roblox-ts

[npm](https://www.npmjs.com/package/@yuna0x0/ink-luau)

```sh
npm install @yuna0x0/ink-luau
```

Zobacz [roblox-ts](../../roblox/roblox-ts/).
