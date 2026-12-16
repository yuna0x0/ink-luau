---
title: Instalacja
description: Dodaj ink-luau do gry Roblox lub do projektu Luau.
sidebar:
  order: 2
---

Projekt nie ma jeszcze żadnego wydania, więc instaluje się go z kopii [repozytorium](https://github.com/yuna0x0/ink-luau).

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

Zobacz [roblox-ts](../../roblox/roblox-ts/).
