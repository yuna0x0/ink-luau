---
title: Kết nối truyện với trò chơi
description: Gọi trò chơi từ truyện, và đọc hoặc thay đổi truyện từ trò chơi.
sidebar:
  order: 3
---

| Để | Hãy dùng |
| --- | --- |
| Gọi trò chơi từ truyện | [Hàm bên ngoài](#external-functions) |
| Cho biết cách trình bày một dòng | [Thẻ](#tags) |
| Chia sẻ giá trị | [Biến](#variables) |
| Hỏi truyện một điều gì đó | [Hàm của truyện](#functions-of-the-story) |

## Hàm bên ngoài

Khai báo hàm trong truyện. Một hàm ink có cùng tên là hàm dự phòng của nó, dùng ở những nơi không có trò chơi, chẳng hạn như khi xem trước:

```ink
EXTERNAL give(item)

* [Take the key]
	~ give("Key")
	You take the key.
- -> END

=== function give(item)
~ return
```

Gắn hàm Luau trước lần gọi `Continue` đầu tiên:

```luau
story:BindExternalFunction("give", function(item)
	table.insert(backpack, item)
end)
```

Hàm nhận trực tiếp các đối số và có thể trả về số, văn bản, boolean hoặc danh sách. Hàm không nên yield, vì truyện đang ở giữa một bước.

### Hàm không có tác dụng phụ

Truyện chạy trước một chút so với dòng đang hiển thị để biết văn bản tiếp theo có thuộc cùng dòng đó hay không. Theo mặc định, hàm bên ngoài không bị gọi sớm. Hãy truyền `true` làm đối số cuối cùng cho hàm chỉ trả về một giá trị. Khi đó hàm có thể được gọi sớm hơn và nhiều hơn một lần:

```luau
story:BindExternalFunction("coins", function()
	return player.coins
end, true)
```

Hãy dùng mặc định cho mọi thứ làm thay đổi trò chơi.

### Hàm dự phòng

Đặt `story.allowExternalFunctionFallbacks = true` để dùng các hàm ink cho mọi hàm chưa được gắn. Nếu không, lần gọi `Continue` đầu tiên sẽ báo lỗi khi thiếu hàm.

## Thẻ

`currentTags` chứa các thẻ (tag) của dòng hiện tại, `choice.tags` chứa các thẻ của một lựa chọn, `globalTags` chứa các thẻ ở đầu truyện. Thẻ là văn bản không có dạng cố định. Một dạng phổ biến là tên kèm theo giá trị:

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

Thẻ có thể chứa các giá trị của truyện, như `# mood: {mood}`.

## Biến

```luau
story.variablesState.health = 10
print(story.variablesState.health)

story:ObserveVariable("health", function(name, value)
	updateHealthBar(value)
end)
```

Chỉ có thể đặt giá trị hoặc theo dõi những biến mà truyện khai báo bằng `VAR` hoặc `LIST`. Hàm theo dõi được gọi một lần sau `Continue`, với giá trị cuối cùng.

## Hàm của truyện

```luau
local result, text = story:EvaluateFunction("price", "sword")
```

Đoạn mã này gọi `=== function price(item)` của truyện. Giá trị thứ hai là văn bản mà hàm đã in ra.

## Bảo mật

- Truyện chỉ có thể gọi các hàm mà trò chơi đã gắn. Runtime không chạy mã từ truyện hay bản lưu, và không tra cứu biến toàn cục theo tên.
- Hãy kiểm tra đối số của những hàm có tác động lâu dài, như bạn làm với các dữ liệu đầu vào khác.
- Trong trò chơi nhiều người chơi, hãy chạy truyện trên máy chủ. Xem [Trò chơi Roblox](../../roblox/games/).
