---
title: Hazırlık ve testler
description: Araçları edinin, testleri çalıştırın ve bir değişikliği denetleyin.
sidebar:
  order: 1
---

```sh
git clone https://github.com/yuna0x0/ink-luau
cd ink-luau
rokit install
```

[Rokit](https://github.com/rojo-rbx/rokit), araçların `rokit.toml` dosyasındaki sürümlerini kurar.

## Testleri çalıştırma

Aynı testler üç ortamda çalışır:

```sh
lune run tests/run
luau tests/run.luau
rojo build test.project.json -o test.rbxl
```

`test.rbxl` dosyasını Roblox Studio'da açın, Run düğmesine basın ve Output penceresini okuyun.

| Test | Nasıl çalıştırılır? |
| --- | --- |
| Sunucu, istemciler ve kayıtlar | `tests/multiplayer` klasörünü place, `tests/multiplayer/plugin.project.json` dosyasını yerel eklenti olarak oluşturun, ardından place'i Studio'da açın |
| Wally, pesde, npm | `python3 tools/check-packages.py` (Python 3.11+) |
| roblox-ts | `pnpm install --frozen-lockfile` ve `pnpm test:roblox-ts`, ardından Studio'da `build/ink-roblox-ts.rbxl` dosyasını çalıştırın |
| Test kapsamı | `lune run tools/lune/coverage` |

## Bir değişikliği denetleme

```sh
stylua --check modules tests tools/lune plugin example starter site/src
selene modules/ink/src tests tools/lune modules/cli/src plugin/core modules/roblox/src/core
luau-lsp analyze --platform standard --ignore "tests/roblox*.luau" --ignore "tests/multiplayer/**" --ignore "tests/registry/**" modules/ink/src tests plugin/core modules/roblox/src/core
```

CI bu denetimleri, Lune ve Luau altındaki testleri çalıştırır, tüm modelleri ve place'leri oluşturur. Roblox Studio'yu çalıştırmaz, bu nedenle orada neyi denetlediğinizi pull request'te belirtin.

## GitHub sürüm dosyaları

`v0.2.0` sonrasındaki ortak sürümleri yayımlamadan önce altı dosyanın tümünü doğrulayın.

- `ink.rbxm`, `InkRoblox.rbxm`, `InkDebugger.rbxm`
- `LICENSE`, `THIRD-PARTY-NOTICES.md`, `SHA256SUMS`

InkStudio ayrı yayımlanır. CLI aracını pesde üzerinden, Ferry örneğini ise `main` dalından edinebilirsiniz.

## Kurallar

- `modules/ink/src` yalnızca Luau standart kütüphanesini kullanır.
- Davranış, resmî derleyiciyi ve çalışma zamanını izler. Bunlar inkle'ın belgelerinden farklıysa program esas alınır.
- Genel API'yi değiştirirseniz `modules/*/index.d.ts` dosyasını da değiştirin. API başvurusu yorumlardan oluşturulduğu için her genel üyenin bir yorumu olmalıdır.
- Başka bir projeden kod kopyalamadan veya port etmeden önce `agent/rules/sources.md` dosyasını okuyun.
