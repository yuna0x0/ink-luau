---
title: Cài đặt
description: Thêm ink-luau vào một trò chơi Roblox hoặc một dự án Luau.
sidebar:
  order: 2
---

Để viết và xem trước truyện trong Studio, hãy [cài trình biên tập](../../roblox/studio-plugin/#install) từ Roblox Creator Store hoặc dùng bản sao cục bộ. Đối với trình biên dịch, môi trường chạy và các mô-đun trò chơi, hãy bắt đầu bằng một bản sao của [kho mã nguồn](https://github.com/yuna0x0/ink-luau).

[ink.rbxm](https://github.com/yuna0x0/ink-luau/releases/download/v0.1.0/ink.rbxm) | [InkRoblox.rbxm](https://github.com/yuna0x0/ink-luau/releases/download/v0.1.0/InkRoblox.rbxm) | [InkStudio.rbxm](https://github.com/yuna0x0/ink-luau/releases/download/v0.1.0/InkStudio.rbxm) | [Ferry.rbxl](https://github.com/yuna0x0/ink-luau/releases/download/v0.1.0/Ferry.rbxl)

## Trình biên dịch và môi trường thực thi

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

[npm](https://www.npmjs.com/package/@yuna0x0/ink-luau)

```sh
npm install @yuna0x0/ink-luau
```

Xem [roblox-ts](../../roblox/roblox-ts/).
