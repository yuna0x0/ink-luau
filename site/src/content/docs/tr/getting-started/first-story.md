---
title: İlk hikâye
description: Bir hikâyeyi derleyin, satırlarını yazdırın ve bir seçim yapın.
sidebar:
  order: 3
---

Bu program bir hikâyeyi derler ve sonuna kadar oynatır. Her zaman ilk seçeneği seçer.

```luau
local ink = require("./ink")

local source = [[
VAR coins = 5
The ferry is here. A ticket is 3 coins.
* [Buy a ticket]
	~ coins -= 3
	You have {coins} coins left.
* [Wait] You stay on the pier.
- -> END
]]

-- Kaynak geçerli değilse hata verir
local story = assert(ink.Compiler.new(source):Compile())

while true do
	while story.canContinue do
		print(story:Continue())
	end
	if #story.currentChoices == 0 then
		break
	end
	for _, choice in story.currentChoices do
		print(choice.index, choice.text)
	end
	story:ChooseChoiceIndex(1)
end
```

Çıktısı:

```
The ferry is here. A ticket is 3 coins.

1	Buy a ticket
2	Wait
You have 2 coins left.
```

Her hikâye bu döngüyle oynatılır:

1. [`canContinue`](../../reference/story/#cancontinue) doğru olduğu sürece [`Continue`](../../reference/story/#continue) sıradaki satırı döndürür. Bu satır, satır sonu karakteriyle biter.
2. Ardından [`currentChoices`](../../reference/story/#currentchoices) oyuncunun seçeneklerini içerir. Seçenek yoksa hikâye bitmiştir.
3. [`ChooseChoiceIndex`](../../reference/story/#choosechoiceindex) bir seçim yapar ve hikâye devam edebilir.

## Bir kez derleyin

Oyunlar genellikle hikâyenin kaynağını değil, derlenmiş hâlini içerir. `story:ToJson()` derlenmiş hikâyeyi döndürür, [`compile` komutu](../../guides/command-line/) ise bir dosyaya yazar:

```luau
local story = ink.Story.new(json)
```

Sırada [bir hikâyeyi oyuna bağlama](../../guides/game/) ve bir [Roblox oyununun](../../roblox/games/) her oyuncusu için hikâye çalıştırma konuları var.
