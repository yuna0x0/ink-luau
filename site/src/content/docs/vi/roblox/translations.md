---
title: Bản dịch
description: Dịch các dòng và lựa chọn bằng bảng bản địa hóa của Roblox.
sidebar:
  order: 4
---

## Đánh dấu văn bản

Gán khóa cho một dòng hoặc một lựa chọn bằng thẻ (tag) `loc`, và truyền các biến của nó bằng `arg`:

```ink
You have {coins} coins. # loc: purse # arg coins: {coins}
* [Goodbye. # loc: bye]
```

## Thu thập văn bản

[Biên dịch truyện](../../guides/command-line/), rồi ghi ra một bảng:

```sh
lune run tools/lune/strings story.ink.json strings.csv
```

Trong bảng, biến có dạng `{name}`, và bản dịch có thể đặt nó ở vị trí khác trong câu. Thêm một cột cho mỗi ngôn ngữ và nhập tệp vào Studio dưới dạng `LocalizationTable`. Hãy chạy lại lệnh sau khi truyện thay đổi: lệnh giữ lại các bản dịch.

## Hiển thị bản dịch

Trên máy khách, truyền `translate` cho [hộp thoại](../dialogue/):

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

`getTranslator` dùng ngôn ngữ của người chơi cục bộ và chờ đến khi các bảng được tải xong. Văn bản không có khóa hoặc bản dịch được hiển thị đúng như trong truyện.
