---
title: Çeviriler
description: Satırları ve seçenekleri Roblox yerelleştirme tablolarıyla çevirin.
sidebar:
  order: 4
---

## Metinleri işaretleme

Bir satıra veya seçeneğe `loc` etiketiyle bir anahtar verin ve değişkenlerini `arg` ile aktarın:

```ink
You have {coins} coins. # loc: purse # arg coins: {coins}
* [Goodbye. # loc: bye]
```

## Metinleri toplama

[Hikâyeyi derleyin](../../guides/command-line/), ardından bir tablo yazın:

```sh
lune run tools/lune/strings story.ink.json strings.csv
```

Değişkenler tabloda `{name}` biçimindedir ve çeviri onları cümlenin başka bir yerine koyabilir. Her dil için bir sütun ekleyin ve dosyayı Studio'da `LocalizationTable` olarak içe aktarın. Hikâyeyi değiştirdikten sonra komutu yeniden çalıştırın: çeviriler korunur.

[The Last Ferry çeviri tablosunda](https://github.com/yuna0x0/ink-luau/blob/main/example/strings.csv) 15 dilin tümünü ve para ile sefer sayıları için kullanılan bağımsız değişkenleri bulabilirsiniz.

Demo, etkileşim istemlerinde `ui.talk`, `ui.captain` ve `ui.clerk` anahtarlarını da kullanır. `DialogueView`, `translateSpeaker` seçeneğiyle diyalogun üzerinde aynı adları gösterir. Animasyonlar için özgün `speaker` etiketleri korunur.

## Çevirileri gösterme

İstemcide, [diyalog kutusuna](../dialogue/) `translate` verin:

```luau
local Localisation = require(InkRoblox.Localisation)
local translator = Localisation.getTranslator()

DialogueView.new({
	parent = playerGui,
	onChoose = choose,
	translate = function(item)
		return Localisation.translate(translator, item)
	end,
})
```

`getTranslator`, yerel oyuncunun dilini kullanır ve tablolar yüklenene kadar bekler. Anahtarı veya çevirisi olmayan bir metin, hikâyede olduğu gibi gösterilir.

Studio’da **Test > Player Emulator** menüsünü açın, **Enable Test Profile** seçeneğini etkinleştirin ve testi başlatmadan önce **Locale** alanından dili seçin. Dili değiştirdiğinizde testi durdurup yeniden başlatın.
