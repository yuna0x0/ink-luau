---
title: Dòng lệnh
description: Biên dịch truyện và thu thập văn bản để dịch bằng Lune.
sidebar:
  order: 5
---

**Trong dự án Lune**

```sh
pesde add yuna0x0/ink_cli --target lune --dev --alias ink-luau
pesde install
ink-luau compile -o story.json story.ink
ink-luau strings story.json strings.csv
```

Kho mã nguồn có hai lệnh cho [Lune](https://lune-org.github.io/docs). Hãy chạy chúng trong thư mục của kho mã nguồn sau khi chạy `rokit install`.

## compile

Biên dịch một tệp ink sang JSON.

```sh
lune run tools/lune/compile ferry.ink
lune run tools/lune/compile -c -o story.json ferry.ink
```

| Tùy chọn | Ý nghĩa |
| --- | --- |
| `-o PATH` | Tệp đầu ra. Mặc định: tên của tệp đầu vào, thêm `.json` |
| `-c`, `--count-all-visits` | Đếm số lần ghé thăm mọi knot, stitch, lựa chọn và gather |

`INCLUDE` được tính tương đối so với thư mục của tệp chính và không thể ra ngoài thư mục đó.

## strings

Thu thập văn bản của một truyện đã biên dịch vào một bảng dùng cho tính năng bản địa hóa của Roblox.

```sh
lune run tools/lune/strings story.ink.json strings.csv
```

Hãy chạy lại lệnh sau khi truyện thay đổi: lệnh giữ lại các bản dịch có trong tệp. Xem [Bản dịch](../../roblox/translations/).
