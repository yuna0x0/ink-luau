---
title: Chơi truyện
description: Đọc các dòng và lựa chọn, lưu tiến trình và giữ cho trò chơi phản hồi mượt mà.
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

Các tên gọi giống với runtime C#, vì vậy tài liệu [Running your ink](https://github.com/inkle/ink/blob/master/Documentation/RunningYourInk.md) của inkle cũng áp dụng được.

## Khác biệt so với C#

- Chỉ số của lựa chọn đầu tiên là 1. Bản lưu giữ cách đánh số của C#, nên dùng được ở cả hai nơi.
- Các sự kiện như `onError` là những trường chứa một hàm.
- Số nguyên trong Luau trở thành integer của ink. Xem [Số và danh sách](../values/).
- `EvaluateFunction` trả về kết quả và văn bản đã in.

## Xử lý lỗi

Đặt `onError` để nhận các lỗi và cảnh báo của truyện. Nếu không có, `Continue` sẽ ném ra lỗi Luau khi gặp chúng.

```luau
story.onError = function(message, errorType)
	warn(errorType, message)
end
```

Sau `"Error"`, flow hiện tại của truyện dừng lại. Sau `"Warning"`, flow vẫn tiếp tục.

## Bắt đầu từ một knot

`ChoosePathString` chuyển đến một knot hoặc một stitch. Các đối số tiếp theo được truyền cho các tham số của nó:

```luau
story:ChoosePathString("shop.counter")
story:ChoosePathString("greet", true, "Mira")
```

## Lưu và tải

`story.state` là tiến trình của người chơi:

```luau
local saved = story.state:ToJson()

local story = ink.Story.new(json)
story.state:LoadJson(saved)
```

Bản lưu chứa các biến, số lần ghé thăm, các flow và các lựa chọn hiện tại, nhưng không chứa bản thân truyện. Bản lưu không hợp lệ sẽ gây lỗi và trạng thái vẫn giữ nguyên như trước.

:::caution
Chỉ tải những bản lưu lấy từ nơi lưu trữ của chính bạn. Một bản lưu có thể đặt giá trị cho bất kỳ biến nào của truyện.
:::

## Giới hạn thời gian

Một truyện có thể có những phép tính kéo dài, hoặc một vòng lặp vô tận. `ContinueAsync` dừng lại sau một số mili giây và tiếp tục chính dòng đó ở lần gọi sau:

```luau
-- Mỗi khung hình một lần
if story.canContinue then
	story:ContinueAsync(4)
	if story.asyncContinueComplete then
		print(story.currentText)
	end
end
```

`canContinue` vẫn là true cho đến khi dòng hoàn tất.

## Flow

Flow (luồng) là các vị trí riêng biệt trong cùng một truyện và dùng chung các biến của truyện, ví dụ như hai cuộc hội thoại diễn ra cùng lúc:

```luau
story:SwitchFlow("radio")
story:ChoosePathString("radio_news")
print(story:Continue())
story:SwitchToDefaultFlow()
```
