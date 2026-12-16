---
title: Plugin Studio
description: Phát triển plugin và các bản dịch của nó.
sidebar:
  order: 4
---

## Build

```sh
rojo build plugin.project.json -o InkStudio.rbxm
```

Sao chép tệp này vào thư mục Plugins cục bộ của Studio. Những phần không dùng API của Studio, như tô sáng cú pháp, gợi ý và xem trước, nằm trong `plugin/core` và có kiểm thử trong `tests/authoring.luau`. Hãy kiểm tra thủ công phần còn lại trong Studio, với giao diện sáng và tối, và ở kích thước cửa sổ nhỏ nhất.

## Dịch

Mỗi ngôn ngữ là một tệp trong `plugin/core/languages` với các khóa giống như `en.luau`.

- Để sửa một bản dịch, hãy sửa tệp của ngôn ngữ đó.
- Để thêm một ngôn ngữ, hãy sao chép `en.luau`, đặt tên theo mã locale rồi thêm vào `Language.all` trong `plugin/core/Language.luau`.
- Giữ nguyên `{name}` trong văn bản: một giá trị sẽ thay thế nó.
- Các thuật ngữ của ink, như knot và divert, được giữ bằng tiếng Anh.

Các kiểm thử xác nhận rằng mọi ngôn ngữ đều có đủ khóa và giá trị. Các bản dịch được tạo bằng AI và chưa được người bản ngữ xem lại. Mọi góp ý chỉnh sửa đều được hoan nghênh.
