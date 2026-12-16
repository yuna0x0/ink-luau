---
title: Biên dịch truyện
description: Biên dịch mã nguồn ink, xử lý lỗi và chèn các tệp khác.
sidebar:
  order: 1
---

```luau
local compiler = ink.Compiler.new(source, { sourceFilename = "ferry.ink" })
local story = assert(compiler:Compile())
local json = story:ToJson()
```

`Compile` trả về một [`Story`](../../reference/story/) sẵn sàng để chơi. `ToJson` trả về truyện đã biên dịch theo định dạng của trình biên dịch chính thức, để các runtime ink khác có thể tải.

Toàn bộ tùy chọn nằm trong [tham chiếu API](../../reference/compiler/#compileroptions).

## Lỗi và cảnh báo

Nếu không có hàm xử lý, lỗi trong mã nguồn sẽ được ném ra dưới dạng lỗi Luau. Nếu có `errorHandler`, các thông báo được chuyển đến đó và `Compile` trả về `nil` khi có lỗi:

```luau
local compiler = ink.Compiler.new(source, {
	sourceFilename = "ferry.ink",
	errorHandler = function(message, severity)
		print(message) -- ERROR: 'ferry.ink' line 4: ...
	end,
})
```

Mức độ nghiêm trọng là `"Error"`, `"Warning"`, hoặc `"Author"` đối với dòng `TODO:`. Trình biên dịch dừng ở lỗi đầu tiên.

## Chèn các tệp khác

Thư viện không đọc tệp. Để dùng `INCLUDE`, hãy truyền một `fileHandler` có hai phương thức:

```luau
local files = {
	["main.ink"] = "INCLUDE shop.ink\n-> shop",
	["shop.ink"] = "=== shop ===\nThe shop is closed.\n-> END",
}

local compiler = ink.Compiler.new(files["main.ink"], {
	sourceFilename = "main.ink",
	fileHandler = {
		-- Đổi tên đứng sau INCLUDE thành đường dẫn hoặc khóa
		ResolveInkFilename = function(_, name)
			return name
		end,
		LoadInkFileContents = function(_, key)
			return files[key]
		end,
	},
})
```

[Lệnh `compile`](../command-line/#compile) và [plugin Studio](../../roblox/studio-plugin/) làm việc này cho bạn.

## Đếm mọi lần ghé thăm

Truyện đã biên dịch chỉ đếm số lần ghé thăm đối với những knot và stitch mà truyện có dùng số đếm của chúng. Hãy đặt `countAllVisits = true` nếu trò chơi đọc số đếm bằng [`VisitCountAtPathString`](../../reference/story-state/#visitcountatpathstring).
