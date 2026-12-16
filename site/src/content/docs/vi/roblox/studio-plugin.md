---
title: Plugin Studio
description: Viết, xem trước và lưu truyện ink trong Roblox Studio.
sidebar:
  order: 1
---

## Cài đặt

1. Build plugin bằng `rojo build plugin.project.json -o InkStudio.rbxm`.
2. Sao chép `InkStudio.rbxm` vào thư mục Plugins cục bộ của Studio và khởi động lại Studio.
3. Trong chế độ chỉnh sửa, mở **ink** trên thanh công cụ Plugins.

## Viết truyện

- Hãy thử ví dụ có sẵn, nhấp **Mới** để tạo truyện mới, hoặc nhấp **Nhập** để chọn các tệp `.ink` ở dạng UTF-8. Hãy chọn tệp chính cùng lúc với mọi tệp mà nó chèn vào. Tên tệp không được trùng nhau giữa các thư mục.
- Plugin bắt đầu với `main.ink` nếu có, nếu không thì với tệp đầu tiên. Chọn một tab và nhấp **Đặt làm chính** để thay đổi.
- Các tab là những tệp đang mở. **×** đóng một tab, còn tệp vẫn ở trong dự án. Nút danh sách nằm trước các tab hiển thị mọi tệp của dự án. Hãy mở một tệp ở đó, hoặc nhấp **Đổi tên** hoặc **Xóa**. Nhấp đúp vào một tab cũng đổi tên tệp của nó. Tệp đã xóa sẽ biến mất khỏi place khi bạn lưu.
- **+** thêm một tệp, cùng với dòng `INCLUDE` của nó trong tệp chính. Đổi tên hoặc xóa một tệp cũng thay đổi các dòng chèn tệp đó. Không thể xóa tệp chính.
- Nhấp vào một gợi ý để chèn, và nhấp vào một thông báo ở phía dưới để nhảy đến dòng tương ứng. Dòng và cột của con trỏ hiển thị ở góc dưới.

## Xem trước

Bản xem trước cập nhật sau khi bạn ngừng gõ một lát và giữ lại các lựa chọn đã thực hiện.

- **Chơi** chọn một knot hoặc stitch để bắt đầu từ đó.
- **Lùi** quay lại một lựa chọn trước đó.
- **Trạng thái** hiển thị các biến.

Bản xem trước không có các hàm của trò chơi. Hàm `EXTERNAL` dùng [hàm dự phòng của nó trong ink](../../guides/game/#external-functions).

## Lưu

Nhấp **Lưu** sau khi truyện được biên dịch, rồi lưu place trong Studio. Cho đến lúc đó, các thay đổi chỉ nằm trong bộ nhớ. Những tệp bạn đã nhập không bị thay đổi.

Dự án nằm trong Explorer, bên dưới `ServerStorage.InkStories`. Nhấp đúp vào một tệp của dự án để mở trong trình soạn ink. Các tệp này là module script không chứa mã, nên Studio có thể yêu cầu bạn cho phép plugin thêm script. Để mở trình soạn bằng phím, hãy đặt phím cho **Mở trình soạn ink** trong **File > Customize Shortcuts**.

## Dùng truyện trong trò chơi

`Stories.read` trả về truyện đã biên dịch của một dự án, để dùng cho [`Server`](../games/) hoặc cho `ink.Story.new`:

```luau
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local Stories = require(ReplicatedStorage.InkRoblox.Stories)
local json = Stories.read(ServerStorage.InkStories.main)
```

## Ngôn ngữ

Plugin dùng ngôn ngữ của Studio (**File > Studio Settings**, **Language**): tiếng Đức, Anh, Tây Ban Nha, Pháp, Indonesia, Ý, Nhật, Hàn, Ba Lan, Bồ Đào Nha (Brazil), Thái, Thổ Nhĩ Kỳ, Việt, Trung giản thể và Trung phồn thể. Với các ngôn ngữ khác, plugin hiển thị tiếng Anh. Hãy khởi động lại Studio sau khi thay đổi. Các thông báo của trình biên dịch ink là tiếng Anh.
