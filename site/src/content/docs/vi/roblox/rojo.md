---
title: Rojo và trình soạn thảo khác
description: Giữ các tệp ink trên đĩa, chỉnh sửa trong trình soạn thảo khác và dựng chúng vào một địa điểm bằng Rojo.
sidebar:
  order: 6
---
Một dự án của trình soạn thảo là một thư mục trong `ServerStorage > InkStories`. Một dự án [Rojo](https://rojo.space) có thể dựng cùng thư mục đó từ các tệp, nhờ vậy bạn có thể viết truyện trong trình soạn thảo khác.

## Tệp

```text
default.project.json
main.ink.json
story/main.ink
story/chapter.ink
```

Hãy giữ các tệp ink của một truyện trong một thư mục. `INCLUDE chapter.ink` tìm tệp theo tên.

Hãy lưu các tệp ở dạng UTF-8. Ký tự xuống dòng có thể là LF hoặc CRLF, và dấu thứ tự byte (BOM) ở đầu tệp được chấp nhận. Rojo từ chối tệp văn bản dùng bảng mã khác.

## Tệp dự án

```json
{
	"name": "story",
	"syncRules": [
		{ "pattern": "*.ink", "use": "text", "suffix": "" },
		{ "pattern": "*.ink.json", "use": "text", "suffix": ".ink.json" }
	],
	"tree": {
		"$className": "DataModel",
		"ServerStorage": {
			"InkStories": {
				"$className": "Folder",
				"$attributes": { "InkStoriesRoot": true },
				"Story": {
					"$className": "Folder",
					"$attributes": { "InkProject": true, "InkProjectVersion": 1, "InkMain": "main.ink" },
					"Sources": { "$path": "story" },
					"Compiled": { "$path": "main.ink.json" }
				}
			}
		}
	}
}
```

- `"suffix": ""` giữ `.ink` trong tên của từng tệp. Nếu thiếu, Rojo đặt tên các đối tượng là `main` và `chapter`, và trình soạn thảo không mở được dự án.
- `InkMain` là tên của tệp chính.
- `Compiled` là truyện mà trò chơi chạy. Nếu thiếu mục này, địa điểm chỉ có các tệp ink: hãy mở dự án trong trình soạn thảo rồi chọn **Lưu dự án vào địa điểm** để dựng truyện.

## Dựng

```sh
ink-luau compile -o main.ink.json story/main.ink
rojo build -o game.rbxl
```

Lệnh đầu tiên được mô tả trong [Dòng lệnh](../../guides/command-line/). Hãy chạy lại cả hai lệnh sau khi các tệp thay đổi.

Truyện được lưu từ trình soạn thảo trong Studio thay đổi địa điểm chứ không thay đổi các tệp.

## Đồng bộ trực tiếp

```sh
rojo serve
```

Kết nối plugin Rojo trong Studio. Thay đổi bạn lưu vào một tệp sẽ đến địa điểm, và dự án đang mở trong trình soạn thảo sẽ cập nhật theo. Văn bản bạn chưa lưu trong trình soạn thảo được giữ nguyên. Nếu cùng một tệp thay đổi cả trong trình soạn thảo lẫn trên đĩa, trình soạn thảo giữ văn bản của bạn dưới dạng bản nháp cục bộ.

Khi dự án đang mở, trình soạn thảo cũng ghi một bản dựng mới vào `Compiled` sau thay đổi như vậy, dưới dạng một bước mà Studio có thể hoàn tác. Bản dựng được tạo từ các tệp đã lưu. Văn bản chưa lưu trong trình soạn thảo không nằm trong đó. Các tệp không biên dịch được sẽ để nguyên bản dựng đã lưu. Để tắt, hãy bỏ chọn **Dựng lại sau thay đổi từ bên ngoài** trong cài đặt của trình soạn thảo.

Trạng thái **Đã lưu. Trò chơi dùng bản trước.** có nghĩa là `Compiled` cũ hơn các tệp ink. Hãy chạy lại lệnh biên dịch. Nếu tệp dự án không có mục `Compiled`, hãy chọn **Lưu dự án vào địa điểm**.

Khi kết nối, Rojo ghi các tệp đè lên nội dung mà trình soạn thảo đã lưu. Hãy thực hiện trong các tệp những thay đổi bạn muốn giữ. Điều này bao gồm cả `Compiled` khi tệp dự án có mục cho nó.
