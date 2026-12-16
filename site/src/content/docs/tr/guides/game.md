---
title: Hikâyeyi oyuna bağlama
description: Hikâyeden oyunu çağırın, oyundan hikâyeyi okuyun veya değiştirin.
sidebar:
  order: 3
---

| Amaç | Kullanılacak özellik |
| --- | --- |
| Hikâyeden oyunu çağırmak | [Harici fonksiyonlar](#external-functions) |
| Bir satırın nasıl sunulacağını belirtmek | [Etiketler](#tags) |
| Değerleri paylaşmak | [Değişkenler](#variables) |
| Hikâyeden bilgi istemek | [Hikâyenin fonksiyonları](#functions-of-the-story) |

## Harici fonksiyonlar

Fonksiyonu hikâyede tanımlayın. ink'te aynı ada sahip bir fonksiyon, önizleme gibi oyunun bulunmadığı yerler için yedek görevi görür:

```ink
EXTERNAL give(item)

* [Take the key]
	~ give("Key")
	You take the key.
- -> END

=== function give(item)
~ return
```

Luau fonksiyonunu ilk `Continue` çağrısından önce bağlayın:

```luau
story:BindExternalFunction("give", function(item)
	table.insert(backpack, item)
end)
```

Fonksiyon argümanları doğrudan alır ve sayı, metin, boole değeri veya liste döndürebilir. Hikâye bir adımın ortasında olduğu için fonksiyon yield yapmamalıdır.

### Etkisi olmayan fonksiyonlar

Hikâye, sonraki metnin aynı satıra ait olup olmadığını anlamak için gösterdiği satırın biraz ilerisine kadar çalışır. Varsayılan olarak harici fonksiyonlar erken çağrılmaz. Yalnızca değer döndüren bir fonksiyon için son argüman olarak `true` verin. Bu durumda fonksiyon daha erken ve birden çok kez çağrılabilir:

```luau
story:BindExternalFunction("coins", function()
	return player.coins
end, true)
```

Oyunu değiştiren her şey için varsayılanı kullanın.

### Yedekler

Bağlanmamış her fonksiyon için ink fonksiyonlarını kullanmak üzere `story.allowExternalFunctionFallbacks = true` ayarını yapın. Aksi hâlde eksik bir fonksiyon varsa ilk `Continue` hata verir.

## Etiketler

`currentTags` geçerli satırın, `choice.tags` bir seçeneğin, `globalTags` ise hikâyenin başındaki etiketleri içerir. Etiket, sabit bir biçimi olmayan metindir. Yaygın bir biçim, bir ad ve bir değerdir:

```ink
The door opens. # sound: door # speaker: Narrator
```

```luau
for _, tag in story.currentTags do
	local key, value = string.match(tag, "^(%w+): (.*)$")
	if key == "sound" then
		playSound(value)
	end
end
```

Etiketler, `# mood: {mood}` örneğinde olduğu gibi hikâyedeki değerleri içerebilir.

## Değişkenler

```luau
story.variablesState.health = 10
print(story.variablesState.health)

story:ObserveVariable("health", function(name, value)
	updateHealthBar(value)
end)
```

Yalnızca hikâyenin `VAR` veya `LIST` ile tanımladığı değişkenler ayarlanabilir veya gözlemlenebilir. Gözlemci, `Continue` sonrasında son değerle bir kez çağrılır.

## Hikâyenin fonksiyonları

```luau
local result, text = story:EvaluateFunction("price", "sword")
```

Bu kod, hikâyenin `=== function price(item)` fonksiyonunu çağırır. İkinci değer, fonksiyonun yazdırdığı metindir.

## Güvenlik

- Bir hikâye yalnızca oyunun bağladığı fonksiyonları çağırabilir. Çalışma zamanı, hikâyedeki veya kayıttaki kodu çalıştırmaz ve Luau'nun genel değişkenlerini adlarıyla aramaz.
- Kalıcı etkisi olan bir fonksiyonun argümanlarını, diğer girdilerde yaptığınız gibi denetleyin.
- Çok oyunculu bir oyunda hikâyeyi sunucuda çalıştırın. Bkz. [Roblox oyunları](../../roblox/games/).
