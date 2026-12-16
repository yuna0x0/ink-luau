---
title: Hộp thoại
description: Hiển thị các lượt bằng DialogueView, và thêm âm thanh, hoạt ảnh và camera.
sidebar:
  order: 3
---

`DialogueView` lần lượt hiển thị từng dòng của một lượt, rồi đến các lựa chọn. Module hoạt động với chuột, cảm ứng, bàn phím và tay cầm, và phù hợp với điện thoại, máy tính bảng, máy tính và TV. Hãy sao chép module và sửa lại cho hợp với trò chơi của bạn.

![Cuộc trò chuyện với thuyền trưởng trong một trò chơi Roblox, với ba lựa chọn](~/assets/screenshots/game.webp)

![Cùng cuộc trò chuyện đó trên điện thoại](~/assets/screenshots/game-phone.webp)

## Người nói

Một thẻ (tag) hiển thị tên phía trên văn bản:

```ink
The ferry leaves soon. # speaker: Captain
```

## Âm thanh, hoạt ảnh và camera

`onLine` nhận từng dòng cùng các thẻ của dòng khi dòng đó xuất hiện, và `onType` nhận từng ký tự:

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

`onType` không được gọi cho phần còn lại của dòng mà người chơi bấm để hiện hết, hoặc khi bật chế độ giảm chuyển động, vì khi đó toàn bộ văn bản xuất hiện cùng lúc.

## Không có máy chủ

Khung hiển thị này không phụ thuộc vào `Server` và `Client`. Một truyện chạy trên máy khách có thể hiển thị các dòng của mình bằng lượt có cùng dạng:

```luau
view:Show({
	id = 1,
	lines = { { text = "Hello!", tags = { "speaker: Captain" } } },
	choices = { { index = 1, text = "Hi.", tags = {} } },
})
```

Chỉ chạy truyện trên máy khách nếu truyện không có tác động lâu dài, vì người chơi có thể thay đổi những gì máy khách của họ làm.

Toàn bộ tùy chọn và phương thức nằm trong [tham chiếu API](../../reference/dialogue-view/).
