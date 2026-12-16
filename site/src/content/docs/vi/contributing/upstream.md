---
title: So sánh với ink chính thức
description: Cách bản port được kiểm thử so với trình biên dịch và runtime của inkle.
sidebar:
  order: 3
---

Các truyện trong `tests/stories` đã được chương trình C# chính thức biên dịch và chơi. Các kiểm thử so sánh JSON đã biên dịch, văn bản, thẻ, lựa chọn, lỗi và bản lưu của bản port này với kết quả của chương trình đó.

## Thêm một truyện

1. Thêm một thư mục vào `tests/stories/cases` với một tệp `story.ink` giống như các thư mục khác.
2. Đặt một bản sao của [ink](https://github.com/inkle/ink) bên cạnh kho mã nguồn này, ở commit ghi trong `agent/knowledge/upstream.md`.
3. Với .NET 8 SDK trở lên, tạo lại các kết quả mong đợi:

   ```sh
   cd tools/reference
   dotnet build -c Release
   dotnet bin/Release/net8.0/ink-reference.dll tests ../../tests
   ```

4. Chạy kiểm thử.

## Cập nhật theo phiên bản ink mới

`agent/knowledge/upstream.md` nêu commit đã được port và các bước thực hiện. Tóm tắt: đọc các thay đổi của `ink-engine-runtime` và `compiler` kể từ commit đó, port chúng, thêm truyện cho hành vi mới và tạo lại các kết quả.
