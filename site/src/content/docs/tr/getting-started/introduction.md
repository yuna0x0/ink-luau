---
title: Giriş
description: ink ve ink-luau nedir, projeniz için neye ihtiyacınız var?
sidebar:
  order: 1
---

[ink](https://www.inklestudios.com/ink/), inkle'ın seçenekli hikâyeler için geliştirdiği bir betik dilidir. Hikâye, dallarını, değişkenlerini ve mantığını da içeren bir metin dosyasıdır:

```ink
The last ferry of the day waits at the pier.
* [Go aboard] You step onto the deck.
* [Wait] The ferry leaves without you.
- -> END
```

ink-luau, ink derleyicisinin ve çalışma zamanının topluluk tarafından hazırlanan Luau portudur. Oyun, hikâyeden sıradaki satırı ve mevcut seçenekleri ister, bunların nasıl gösterileceğine de kendisi karar verir.

## Hangisini kullanmalı?

| Yapmak istediğiniz | Kullanılacak parça |
| --- | --- |
| Herhangi bir Luau programında hikâye oynatmak | [ink modülü](../../guides/play/) |
| Roblox Studio'da hikâye yazmak | [Studio eklentisi](../../roblox/studio-plugin/) |
| Bir Roblox oyununda konuşmalar yürütmek | ink modülünü de içeren [InkRoblox](../../roblox/games/) |
| Oyunu TypeScript ile yazmak | [npm paketi](../../roblox/roblox-ts/) |
| Hikâyeleri komut satırında derlemek | [Lune komutları](../../guides/command-line/) |

## Uyumluluk

- Port, ink 1.2.1 sürümünü ve ardından gelen bir commit'i ([`4011b8c`](https://github.com/inkle/ink/commit/4011b8c0a01828c61dd2331613c1038a3a5f294b)) temel alır.
- inklecate veya Inky ile derlenen hikâyeler, biçim sürümleri 18 ile 21 arasındaysa yüklenebilir.
- Kayıtlar, resmî çalışma zamanının kayıt biçimini, 10. sürümüyle kullanır.
- ink modülü yalnızca Luau standart kütüphanesini kullanır. Roblox Studio, Lune ve Luau komut satırında test edilmiştir.

## Sonraki adımlar

- Kütüphaneyi [kurun](../installation/), ardından [ilk hikâyenizi oluşturun](../first-story/).
- ink'te yeni misiniz? [ink turuna](../tour/) göz atın veya [deneme alanını](../../playground/) açın.
