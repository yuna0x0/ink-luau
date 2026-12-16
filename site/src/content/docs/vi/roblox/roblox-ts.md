---
title: roblox-ts
description: Dùng module ink trong một trò chơi roblox-ts.
sidebar:
  order: 5
---

Gói npm `@yuna0x0/ink-luau` có trình biên dịch, runtime và các khai báo TypeScript. Gói không có lớp Roblox.

## Cài đặt

[npm](https://www.npmjs.com/package/@yuna0x0/ink-luau)

```sh
npm install @yuna0x0/ink-luau
```

**Cài đặt từ mã nguồn** Chạy `pnpm pack --out ink.tgz` trong kho mã nguồn. Chép `ink.tgz` vào thư mục trò chơi rồi chạy `pnpm add ./ink.tgz` tại đó.

Thêm scope của gói vào `compilerOptions` trong `tsconfig.json`:

```json
"typeRoots": ["node_modules/@rbxts", "node_modules/@yuna0x0"]
```

Ánh xạ cả hai scope trong tệp dự án Rojo, bên dưới `ReplicatedStorage.rbxts_include`:

```json
"node_modules": {
	"$className": "Folder",
	"@rbxts": { "$path": "node_modules/@rbxts" },
	"@yuna0x0": { "$path": "node_modules/@yuna0x0" }
}
```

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
