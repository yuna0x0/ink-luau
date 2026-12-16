---
title: Truyện đầu tiên
description: Biên dịch một truyện, in các dòng của truyện và đưa ra lựa chọn.
sidebar:
  order: 3
---

Chương trình này biên dịch một truyện và chơi đến hết. Chương trình luôn chọn lựa chọn đầu tiên.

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

-- Gây lỗi nếu mã nguồn không hợp lệ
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

Kết quả in ra:

```
The ferry is here. A ticket is 3 coins.

1	Buy a ticket
2	Wait
You have 2 coins left.
```

Mọi truyện đều được chơi bằng vòng lặp này:

1. Khi [`canContinue`](../../reference/story/#cancontinue) còn là true, [`Continue`](../../reference/story/#continue) trả về dòng tiếp theo, kết thúc bằng ký tự xuống dòng.
2. Sau đó, [`currentChoices`](../../reference/story/#currentchoices) chứa các lựa chọn của người chơi. Nếu không có lựa chọn nào thì truyện đã kết thúc.
3. [`ChooseChoiceIndex`](../../reference/story/#choosechoiceindex) chọn một lựa chọn, và truyện có thể tiếp tục.

## Biên dịch một lần

Trò chơi thường được phát hành kèm truyện đã biên dịch thay vì mã nguồn. `story:ToJson()` trả về truyện đã biên dịch, và [lệnh `compile`](../../guides/command-line/) ghi nó vào một tệp:

```luau
local story = ink.Story.new(json)
```

Tiếp theo, hãy xem cách [kết nối truyện với trò chơi](../../guides/game/), hoặc cách chạy truyện cho từng người chơi trong một [trò chơi Roblox](../../roblox/games/).
