---
title: Kurulum
description: ink-luau'yu bir Roblox oyununa veya Luau projesine ekleyin.
sidebar:
  order: 2
---

[İlk NPC ile konuş](../../roblox/studio-plugin/#talk-to-your-first-npc)

Studio’da hikâye yazmak ve önizlemek için [düzenleyiciyi yükleyin](../../roblox/studio-plugin/#install). Roblox Creator Store veya yerel bir dosya kullanabilirsiniz.

- [ink modülü (ink.rbxm)](https://github.com/yuna0x0/ink-luau/releases/download/v0.2.2/ink.rbxm)
- [ink modülüyle birlikte InkRoblox (InkRoblox.rbxm)](https://github.com/yuna0x0/ink-luau/releases/download/v0.2.2/InkRoblox.rbxm)
- [Studio eklentisi (InkStudio.rbxm)](https://github.com/yuna0x0/ink-luau/releases/download/inkstudio-v0.5.3/InkStudio.rbxm)
- [The Last Ferry (Ferry.rbxl)](https://github.com/yuna0x0/ink-luau/raw/main/example/Ferry.rbxl)

## Çok oyunculu diyalog

Bir paket yöneticisi seçin. InkRoblox, ink paketini de kurar. Sürümleri proje dosyalarından değiştirin. InkStudio bu kopyalara dokunmaz.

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

Kendi betiklerinizde bu içe aktarımları kullanın. Başlangıç şablonu Studio modelini kullanır.

```luau
local packages = game:GetService("ReplicatedStorage"):WaitForChild("Packages")
local InkRoblox = require(packages:WaitForChild("InkRoblox"))
local Server, Stories, Interaction = InkRoblox.Server, InkRoblox.Stories, InkRoblox.Interaction
local Client, DialogueView = InkRoblox.Client, InkRoblox.DialogueView
```

[InkRoblox API](../../reference/server/)

<details>
<summary>İsteğe bağlı Studio hata ayıklayıcısı</summary>

InkDebugger paketini ServerScriptService altına yerleştirin. Yalnızca test verilerini kullanın.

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

## Derleyici ve çalışma zamanı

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

## Luau, Lune ve diğerleri

`modules/ink/src` klasörünü projenize kopyalayın ve adını `ink` yapın:

```luau
local ink = require("./ink")
```

## Roblox

Modeller [Rojo](https://rojo.space) ile oluşturulur. Rojo'yu, deponun diğer araçlarıyla birlikte [Rokit](https://github.com/rojo-rbx/rokit) kurar:

```sh
rokit install
```

| Model | Komut | Konum |
| --- | --- | --- |
| ink modülü | `rojo build default.project.json -o ink.rbxm` | `ReplicatedStorage` |
| ink modülüyle birlikte InkRoblox | `rojo build roblox.project.json -o InkRoblox.rbxm` | `ReplicatedStorage` |
| Studio eklentisi | `rojo build plugin.project.json -o InkStudio.rbxm` | Studio'nun yerel Plugins klasörü |

```luau
local ink = require(game:GetService("ReplicatedStorage").ink)
```

Bir Rojo projesinde, `$path` ile doğrudan `modules/ink/src` klasörünü de gösterebilirsiniz.

## roblox-ts

[npm](https://www.npmjs.com/package/@rbxts/ink)

```sh
npm install @rbxts/ink
```

Bkz. [roblox-ts](../../roblox/roblox-ts/).
