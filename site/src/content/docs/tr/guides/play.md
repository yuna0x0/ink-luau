---
title: Hikâye oynatma
description: Satırları ve seçenekleri okuyun, ilerlemeyi kaydedin ve oyunun akıcı çalışmasını sağlayın.
sidebar:
  order: 2
---

```luau
local story = ink.Story.new(json)

while story.canContinue do
	local line = story:Continue()
	print(line, story.currentTags)
end
for _, choice in story.currentChoices do
	print(choice.index, choice.text, choice.tags)
end
story:ChooseChoiceIndex(1)
```

Adlar C# çalışma zamanındakilerle aynıdır, bu nedenle inkle'ın [Running your ink](https://github.com/inkle/ink/blob/master/Documentation/RunningYourInk.md) belgesi burada da geçerlidir.

## C# ile farklar

- İlk seçeneğin dizini 1'dir. Kayıtlar C# numaralarını korur, bu nedenle her ikisinde de çalışır.
- `onError` gibi olaylar, tek bir fonksiyon tutan alanlardır.
- Luau'daki bir tam sayı, ink'te de tam sayı olur. Bkz. [Sayılar ve listeler](../values/).
- `EvaluateFunction`, sonucu ve yazdırılan metni döndürür.

## Hataları işleme

Hikâyenin hatalarını ve uyarılarını almak için `onError` alanını ayarlayın. Ayarlanmazsa `Continue` bunlar için bir Luau hatası verir.

```luau
story.onError = function(message, errorType)
	warn(errorType, message)
end
```

Bir `"Error"` sonrasında hikâyenin geçerli flow'u durur. Bir `"Warning"` sonrasında hikâye devam eder.

## Bir knot'tan başlama

`ChoosePathString` bir knot'a veya stitch'e gider. Ek argümanlar onun parametrelerine aktarılır:

```luau
story:ChoosePathString("shop.counter")
story:ChoosePathString("greet", true, "Mira")
```

## Kaydetme ve yükleme

`story.state`, oyuncunun ilerlemesidir:

```luau
local saved = story.state:ToJson()

local story = ink.Story.new(json)
story.state:LoadJson(saved)
```

Kayıt, değişkenleri, ziyaret sayılarını, flow'ları ve mevcut seçenekleri içerir, hikâyenin kendisini içermez. Geçersiz bir kayıt hata verir ve durumu olduğu gibi bırakır.

:::caution
Yalnızca kendi depolama alanınızdan gelen kayıtları yükleyin. Bir kayıt, hikâyenin herhangi bir değişkenini ayarlayabilir.
:::

## Süreyi sınırlama

Bir hikâyede uzun hesaplamalar veya sonsuz bir döngü olabilir. `ContinueAsync`, belirtilen milisaniye kadar çalıştıktan sonra durur ve sonraki çağrıda aynı satırla devam eder:

```luau
-- Her karede bir kez
if story.canContinue then
	story:ContinueAsync(4)
	if story.asyncContinueComplete then
		print(story.currentText)
	end
end
```

Satır tamamlanana kadar `canContinue` doğru kalır.

## Flow'lar

Flow'lar, aynı hikâyede değişkenleri paylaşan ayrı konumlardır. Örneğin, aynı anda süren iki konuşma için kullanılabilir:

```luau
story:SwitchFlow("radio")
story:ChoosePathString("radio_news")
print(story:Continue())
story:SwitchToDefaultFlow()
```
