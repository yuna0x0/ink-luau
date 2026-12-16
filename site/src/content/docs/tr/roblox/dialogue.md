---
title: Diyalog kutusu
description: Turları DialogueView ile gösterin, sesler, animasyonlar ve kameralar ekleyin.
sidebar:
  order: 3
---

`DialogueView`, bir turun satırlarını birbiri ardına, ardından seçeneklerini gösterir. Fare, dokunma, klavye ve oyun kumandasıyla çalışır. Telefonlara, tabletlere, bilgisayarlara ve televizyonlara uyum sağlar. Modülü kopyalayın ve oyununuza uyacak şekilde değiştirin.

![Bir Roblox oyununda kaptanla üç seçenekli bir konuşma](~/assets/screenshots/game.webp)

![Aynı konuşma bir telefonda](~/assets/screenshots/game-phone.webp)

## Konuşanlar

Bir etiket, metnin üzerinde bir ad gösterir:

```ink
The ferry leaves soon. # speaker: Captain
```

## Sesler, animasyonlar ve kamera

`onLine` her satırı göründüğü anda etiketleriyle birlikte, `onType` ise her karakteri alır:

```luau
DialogueView.new({
	parent = playerGui,
	onChoose = choose,
	onLine = function(line)
		for _, tag in line.tags do
			local name = string.match(tag, "^anim: (.*)$")
			if name then
				playAnimation(name)
			end
		end
	end,
	onType = function(line, character)
		if character ~= " " then
			typingSound:Play()
		end
	end,
})
```

`onType`, oyuncunun tamamladığı bir satırın kalanı için çağrılmaz. Metnin bir kerede göründüğü azaltılmış hareket ayarında da çağrılmaz.

## Sunucu olmadan

Görünüm, `Server` ve `Client` modüllerine bağlı değildir. İstemcide çalışan bir hikâye, satırlarını aynı biçimdeki bir turla gösterebilir:

```luau
view:Show({
	id = 1,
	lines = { { text = "Hello!", tags = { "speaker: Captain" } } },
	choices = { { index = 1, text = "Hi.", tags = {} } },
})
```

Bir hikâyeyi yalnızca kalıcı etkisi yoksa istemcide çalıştırın, çünkü oyuncular kendi istemcilerinin ne yaptığını değiştirebilir.

Tüm ayarlar ve yöntemler [API başvurusunda](../../reference/dialogue-view/) yer alır.
