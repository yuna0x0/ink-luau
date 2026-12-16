---
title: Giới thiệu
description: ink và ink-luau là gì, và bạn cần gì cho dự án của mình.
sidebar:
  order: 1
---

[ink](https://www.inklestudios.com/ink/) là ngôn ngữ kịch bản của inkle dành cho những truyện có lựa chọn. Một truyện là một tệp văn bản chứa cả các nhánh, biến và logic của truyện:

```ink
The last ferry of the day waits at the pier.
* [Go aboard] You step onto the deck.
* [Wait] The ferry leaves without you.
- -> END
```

ink-luau là bản port do cộng đồng thực hiện của trình biên dịch và runtime ink sang Luau. Trò chơi yêu cầu truyện đưa ra dòng tiếp theo và các lựa chọn hiện tại, rồi quyết định cách hiển thị chúng.

## Nên dùng gì

| Bạn muốn | Hãy dùng |
| --- | --- |
| Chơi truyện trong một chương trình Luau bất kỳ | [Module ink](../../guides/play/) |
| Viết truyện trong Roblox Studio | [Plugin Studio](../../roblox/studio-plugin/) |
| Chạy các cuộc hội thoại trong một trò chơi Roblox | [InkRoblox](../../roblox/games/), có chứa module ink |
| Viết trò chơi bằng TypeScript | [Gói npm](../../roblox/roblox-ts/) |
| Biên dịch truyện từ dòng lệnh | [Các lệnh Lune](../../guides/command-line/) |

## Khả năng tương thích

- Bản port dựa theo ink 1.2.1 cộng thêm một commit ([`4011b8c`](https://github.com/inkle/ink/commit/4011b8c0a01828c61dd2331613c1038a3a5f294b)).
- Có thể tải các truyện được biên dịch bằng inklecate hoặc Inky nếu định dạng của chúng là phiên bản 18 đến 21.
- Bản lưu dùng định dạng của runtime chính thức, phiên bản 10.
- Module ink chỉ dùng thư viện chuẩn của Luau. Module được kiểm thử trong Roblox Studio, Lune và dòng lệnh Luau.

## Các bước tiếp theo

- [Cài đặt](../installation/) thư viện, rồi [tạo truyện đầu tiên](../first-story/).
- Bạn mới làm quen với ink? Hãy đi [một vòng quanh ink](../tour/) hoặc mở [playground](../../playground/).
