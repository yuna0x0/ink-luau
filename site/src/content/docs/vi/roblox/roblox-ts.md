---
title: roblox-ts
description: Dùng ink, InkRoblox và InkDebugger trong TypeScript.
sidebar:
  order: 5
---

[Chỉ trình biên dịch và môi trường chạy](https://www.npmjs.com/package/@rbxts/ink)

```sh
npm install @rbxts/ink
```

## Cài đặt

**Hội thoại nhiều người chơi**

```sh
npm install @rbxts/ink @rbxts/ink-roblox
```

Kiểm tra `compilerOptions` trong `tsconfig.json`. Giữ lại các đường dẫn kiểu khác mà dự án cần.

```json
"typeRoots": ["node_modules/@rbxts"]
```

Ánh xạ riêng từng gói trong Rojo. Không chia sẻ toàn bộ phạm vi nếu có InkDebugger.

Nếu chỉ dùng ink, hãy bỏ mục `ink-roblox` trong Rojo.

[default.project.json](https://github.com/yuna0x0/ink-luau/blob/main/tests/roblox-ts/default.project.json)

**ReplicatedStorage > rbxts_include**

```json
"node_modules": {
  "$className": "Folder",
  "@rbxts": {
    "$className": "Folder",
    "ink": { "$path": "node_modules/@rbxts/ink" },
    "ink-roblox": { "$path": "node_modules/@rbxts/ink-roblox" }
  }
}
```

```ts
import { Server } from "@rbxts/ink-roblox";

const server = new Server({ story: json });
```

<details>
<summary>Trình gỡ lỗi Studio tùy chọn</summary>

Đặt InkDebugger trong ServerScriptService. Chỉ dùng dữ liệu thử nghiệm.

```sh
npm install @rbxts/ink-debugger
```

**ServerScriptService**

```json
"node_modules": {
  "$className": "Folder",
  "@rbxts": {
    "$className": "Folder",
    "ink-debugger": { "$path": "node_modules/@rbxts/ink-debugger" }
  }
}
```

```ts
import { attach } from "@rbxts/ink-debugger";

if (game.GetService("RunService").IsStudio()) {
    attach(server, "View");
}
```

[InkDebugger API](../../reference/ink-debugger/)

</details>

## Chuyển đổi

| Gói cũ (≤ 0.2.1) | Gói mới (≥ 0.2.2) |
| --- | --- |
| `@yuna0x0/ink-luau` | `@rbxts/ink` |
| `@yuna0x0/ink-roblox` | `@rbxts/ink-roblox` |
| `@yuna0x0/ink-roblox-debugger` | `@rbxts/ink-debugger` |

1. Trong `package.json`, chỉ thay các gói ink đang dùng. Chọn cùng một phiên bản cho các gói này và chạy `npm install` để cập nhật tệp khóa.
2. Cập nhật đồng thời các lệnh nhập trong TypeScript và đường dẫn Rojo. Nếu đang chia sẻ toàn bộ thư mục `@rbxts`, hãy thay ánh xạ này bằng từng mục riêng cho mỗi gói dùng chung, kể cả các thư viện khác của trò chơi. Chỉ đặt InkDebugger trên máy chủ.
3. Chỉ xóa `node_modules/@yuna0x0` khỏi `typeRoots` nếu không gói nào khác cần đường dẫn này. Biên dịch lại bằng `npx rbxtsc`.

## Sử dụng

```ts
import ink from "@rbxts/ink";

const story = new ink.Story(json);
while (story.canContinue) {
	print(story.Continue(), story.currentTags);
}

const first = story.currentChoices[0];
if (first !== undefined) {
	story.ChooseChoiceIndex(first.index);
}
```

- Mảng trong TypeScript bắt đầu từ 0, nhưng `index` của lựa chọn đầu tiên là 1. Hãy truyền nguyên `choice.index` cho `ChooseChoiceIndex`.
- `new ink.Compiler(source).Compile()` biên dịch mã nguồn ink. Hãy kiểm tra để chắc rằng kết quả không phải là `undefined` nếu bạn truyền `errorHandler`.
- `const [result, text] = story.EvaluateFunction("add", 1, 2)` đọc cả hai giá trị trả về.

Xem [các khai báo](../../reference/roblox-ts/).
