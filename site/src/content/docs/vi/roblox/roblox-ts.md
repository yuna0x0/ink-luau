---
title: roblox-ts
description: Dùng ink, InkRoblox và InkDebugger trong TypeScript.
sidebar:
  order: 5
---

[Chỉ trình biên dịch và môi trường chạy](https://www.npmjs.com/package/@yuna0x0/ink-luau)

```sh
npm install @yuna0x0/ink-luau
```

## Cài đặt

**Hội thoại nhiều người chơi**

```sh
npm install @yuna0x0/ink-luau @yuna0x0/ink-roblox
```

Thêm scope của gói vào `compilerOptions` trong `tsconfig.json`:

```json
"typeRoots": ["node_modules/@rbxts", "node_modules/@yuna0x0"]
```

Ánh xạ riêng từng gói trong Rojo. Không chia sẻ toàn bộ phạm vi nếu có InkDebugger.

Nếu chỉ dùng ink, hãy bỏ mục `ink-roblox` trong Rojo.

[default.project.json](https://github.com/yuna0x0/ink-luau/blob/main/tests/roblox-ts/default.project.json)

**ReplicatedStorage > rbxts_include**

```json
"node_modules": {
  "$className": "Folder",
  "@rbxts": { "$path": "node_modules/@rbxts" },
  "@yuna0x0": {
    "$className": "Folder",
    "ink-luau": { "$path": "node_modules/@yuna0x0/ink-luau" },
    "ink-roblox": { "$path": "node_modules/@yuna0x0/ink-roblox" }
  }
}
```

```ts
import { Server } from "@yuna0x0/ink-roblox";

const server = new Server({ story: json });
```

<details>
<summary>Trình gỡ lỗi Studio tùy chọn</summary>

Đặt InkDebugger trong ServerScriptService. Chỉ dùng dữ liệu thử nghiệm.

```sh
npm install @yuna0x0/ink-roblox-debugger
```

**ServerScriptService**

```json
"node_modules": {
  "$className": "Folder",
  "@yuna0x0": {
    "$className": "Folder",
    "ink-roblox-debugger": { "$path": "node_modules/@yuna0x0/ink-roblox-debugger" }
  }
}
```

```ts
import { attach } from "@yuna0x0/ink-roblox-debugger";

if (game.GetService("RunService").IsStudio()) {
    attach(server, "View");
}
```

[InkDebugger API](../../reference/ink-debugger/)

</details>

## Sử dụng

```ts
import ink from "@yuna0x0/ink-luau";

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
