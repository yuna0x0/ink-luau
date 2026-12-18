---
title: Yapı
description: Depoda neyin nerede olduğu.
sidebar:
  order: 2
---

| Klasör | İçerik |
| --- | --- |
| `modules/ink/src` | Çalışma zamanı ve `modules/ink/src/compiler` içinde derleyici |
| `modules/roblox/src` | Roblox katmanı. `modules/roblox/src/core`, Roblox API'lerini kullanmaz |
| `modules/debugger` | Studio’da değişkenleri inceleme |
| `modules/cli` | Hikâyeleri derleme ve çevirileri dışa aktarma |
| `starter` | NPC ve diyalog şablonu |
| `plugin` | Studio eklentisi. `plugin/core`, Studio API'lerini kullanmaz |
| `example` | Örnek place |
| `place` | Tüm place'lerin paylaştığı ayarlar |
| `tests` | Testler, hikâyeler ve beklenen sonuçları |
| `tools` | Lune komutları, C# ile yazılmış referans programı ve diğer betikler |
| `site` | Bu site |
| `agent` | Projenin kararları, araştırmaları ve ilerleme durumu |

## Çalışma zamanı ve derleyici

`modules/ink/src/init.luau` genel API'yi dışa aktarır.

| Modül | Amaç |
| --- | --- |
| `Story` | İçeriği çalıştırır ve genel yöntemleri sunar |
| `StoryState`, `CallStack`, `VariablesState`, `StatePatch` | Oyuncunun ilerlemesi |
| `Objects`, `Path`, `Serialisation`, `SimpleJson` | Derlenmiş hikâye ve JSON'u |
| `NativeFunctions`, `Numbers`, `SeededRandom` | .NET'teki gibi işleçler, sayı türleri ve rastgele sayılar |
| `InkList`, `ListDefinition`, `ListDefinitions` | Listeler |
| `HostValues` | Luau ve ink değerleri arasında dönüştürme yapar |
| `compiler/Parser`, `compiler/Expression`, `compiler/Source` | ink kaynağını okur |
| `compiler/Weave`, `compiler/Branches`, `compiler/Emitter` | Çalışma zamanı nesnelerini yazar |

## Kararlar

`agent/decisions` klasöründe her büyük karar için numaralı bir kayıt vardır, örneğin API, sayı türleri, düzenleyici ve Roblox katmanı için. Değişen bir karar için yeni bir kayıt eklenir.
