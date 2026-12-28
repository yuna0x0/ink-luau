---
title: Cài đặt
description: Thêm ink-luau vào một trò chơi Roblox hoặc một dự án Luau.
sidebar:
  order: 2
---

[Trò chuyện với NPC đầu tiên](../../roblox/studio-plugin/#talk-to-your-first-npc)

Để viết và xem trước truyện trong Studio, hãy [cài trình biên tập](../../roblox/studio-plugin/#install) từ Roblox Creator Store hoặc dùng bản sao cục bộ.

- [Module ink (ink.rbxm)](https://github.com/yuna0x0/ink-luau/releases/download/v0.2.2/ink.rbxm)
- [InkRoblox, kèm module ink (InkRoblox.rbxm)](https://github.com/yuna0x0/ink-luau/releases/download/v0.2.2/InkRoblox.rbxm)
- [Plugin Studio (InkStudio.rbxm)](https://github.com/yuna0x0/ink-luau/releases/download/inkstudio-v0.5.3/InkStudio.rbxm)
- [The Last Ferry (Ferry.rbxl)](https://github.com/yuna0x0/ink-luau/raw/main/example/Ferry.rbxl)

## Hội thoại nhiều người chơi

Chọn một trình quản lý gói. InkRoblox sẽ cài cả ink. Đổi phiên bản trong tệp dự án. InkStudio giữ nguyên các bản này.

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

Dùng các lệnh nhập này trong mã của bạn. Mẫu khởi đầu dùng mô hình Studio.

```luau
local packages = game:GetService("ReplicatedStorage"):WaitForChild("Packages")
local InkRoblox = require(packages:WaitForChild("InkRoblox"))
local Server, Stories, Interaction = InkRoblox.Server, InkRoblox.Stories, InkRoblox.Interaction
local Client, DialogueView = InkRoblox.Client, InkRoblox.DialogueView
```

[InkRoblox API](../../reference/server/)

<details>
<summary>Trình gỡ lỗi Studio tùy chọn</summary>

Đặt InkDebugger trong ServerScriptService. Chỉ dùng dữ liệu thử nghiệm.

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

## Trình biên dịch và môi trường thực thi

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

## Luau, Lune và các môi trường khác

Sao chép thư mục `modules/ink/src` vào dự án của bạn và đặt tên là `ink`:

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

Trong một dự án Rojo, bạn cũng có thể trỏ một `$path` đến thư mục `modules/ink/src`.

## roblox-ts

[npm](https://www.npmjs.com/package/@rbxts/ink)

```sh
npm install @rbxts/ink
```

Xem [roblox-ts](../../roblox/roblox-ts/).
