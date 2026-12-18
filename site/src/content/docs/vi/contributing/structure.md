---
title: Cấu trúc
description: Vị trí của từng phần trong kho mã nguồn.
sidebar:
  order: 2
---

| Thư mục | Nội dung |
| --- | --- |
| `modules/ink/src` | Runtime, và trình biên dịch trong `modules/ink/src/compiler` |
| `modules/roblox/src` | Lớp Roblox. `modules/roblox/src/core` không dùng API của Roblox |
| `modules/debugger` | Kiểm tra biến trong Studio |
| `modules/cli` | Biên dịch truyện và xuất bản dịch |
| `starter` | Mẫu NPC và hội thoại |
| `plugin` | Plugin Studio. `plugin/core` không dùng API của Studio |
| `example` | Place ví dụ |
| `place` | Các thiết lập mà mọi place dùng chung |
| `tests` | Kiểm thử, cùng các truyện và kết quả mong đợi |
| `tools` | Các lệnh Lune, chương trình tham chiếu bằng C# và các script khác |
| `site` | Trang web này |
| `agent` | Các quyết định, nghiên cứu và tiến độ của dự án |

## Runtime và trình biên dịch

`modules/ink/src/init.luau` xuất API công khai.

| Module | Mục đích |
| --- | --- |
| `Story` | Chạy nội dung và cung cấp các phương thức công khai |
| `StoryState`, `CallStack`, `VariablesState`, `StatePatch` | Tiến trình của người chơi |
| `Objects`, `Path`, `Serialisation`, `SimpleJson` | Truyện đã biên dịch và JSON của nó |
| `NativeFunctions`, `Numbers`, `SeededRandom` | Toán tử, kiểu số và số ngẫu nhiên như trong .NET |
| `InkList`, `ListDefinition`, `ListDefinitions` | Danh sách |
| `HostValues` | Chuyển đổi giữa giá trị Luau và giá trị ink |
| `compiler/Parser`, `compiler/Expression`, `compiler/Source` | Đọc mã nguồn ink |
| `compiler/Weave`, `compiler/Branches`, `compiler/Emitter` | Viết ra các đối tượng của runtime |

## Các quyết định

`agent/decisions` có một bản ghi được đánh số cho mỗi quyết định lớn, như API, các kiểu số, trình soạn và lớp Roblox. Khi một quyết định thay đổi, một bản ghi mới được thêm vào.
