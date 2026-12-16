---
title: Cài đặt
description: Thêm ink-luau vào một trò chơi Roblox hoặc một dự án Luau.
sidebar:
  order: 2
---

Dự án chưa có bản phát hành nào, vì vậy cần cài đặt từ một bản sao của [kho mã nguồn](https://github.com/yuna0x0/ink-luau).

## Luau, Lune và các môi trường khác

Sao chép thư mục `src` vào dự án của bạn và đặt tên là `ink`:

```luau
local ink = require("./ink")
```

## Roblox

Các model được build bằng [Rojo](https://rojo.space). [Rokit](https://github.com/rojo-rbx/rokit) cài đặt Rojo cùng các công cụ khác của kho mã nguồn:

```sh
rokit install
```

| Model | Lệnh | Vị trí |
| --- | --- | --- |
| Module ink | `rojo build default.project.json -o ink.rbxm` | `ReplicatedStorage` |
| InkRoblox, kèm module ink | `rojo build roblox.project.json -o InkRoblox.rbxm` | `ReplicatedStorage` |
| Plugin Studio | `rojo build plugin.project.json -o InkStudio.rbxm` | Thư mục Plugins cục bộ của Studio |

```luau
local ink = require(game:GetService("ReplicatedStorage").ink)
```

Trong một dự án Rojo, bạn cũng có thể trỏ một `$path` đến thư mục `src`.

## roblox-ts

Xem [roblox-ts](../../roblox/roblox-ts/).
