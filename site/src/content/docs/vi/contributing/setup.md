---
title: Thiết lập và kiểm thử
description: Cài đặt công cụ, chạy kiểm thử và kiểm tra thay đổi.
sidebar:
  order: 1
---

```sh
git clone https://github.com/yuna0x0/ink-luau
cd ink-luau
rokit install
```

[Rokit](https://github.com/rojo-rbx/rokit) cài đặt các công cụ theo phiên bản ghi trong `rokit.toml`.

## Chạy kiểm thử

Cùng một bộ kiểm thử chạy trong ba môi trường:

```sh
lune run tests/run
luau tests/run.luau
rojo build test.project.json -o test.rbxl
```

Mở `test.rbxl` trong Roblox Studio, nhấn Run và đọc cửa sổ Output.

| Kiểm thử | Cách chạy |
| --- | --- |
| Máy chủ, máy khách và bản lưu | Build `tests/multiplayer` thành một place và `tests/multiplayer/plugin.project.json` thành một plugin cục bộ, rồi mở place đó trong Studio |
| Wally, pesde, npm | `python3 tools/check-packages.py` (Python 3.11+) |
| roblox-ts | `pnpm install --frozen-lockfile` và `pnpm test:roblox-ts`, rồi chạy `build/ink-roblox-ts.rbxl` trong Studio |
| Độ bao phủ mã | `lune run tools/lune/coverage` |

## Kiểm tra thay đổi

```sh
stylua --check modules tests tools/lune plugin example starter site/src
selene modules/ink/src tests tools/lune modules/cli/src plugin/core modules/roblox/src/core
luau-lsp analyze --platform standard --ignore "tests/roblox*.luau" --ignore "tests/multiplayer/**" --ignore "tests/registry/**" modules/ink/src tests plugin/core modules/roblox/src/core
```

CI chạy các bước kiểm tra này, các kiểm thử trong Lune và Luau, và build mọi model và place. CI không chạy Roblox Studio, vì vậy hãy ghi trong pull request những gì bạn đã kiểm tra ở đó.

## Tệp phát hành trên GitHub

Với các bản phát hành chung sau `v0.2.0`, hãy kiểm tra cả sáu tệp trước khi phát hành.

- `ink.rbxm`, `InkRoblox.rbxm`, `InkDebugger.rbxm`
- `LICENSE`, `THIRD-PARTY-NOTICES.md`, `SHA256SUMS`

InkStudio được phát hành riêng. Bạn có thể tải CLI qua pesde và lấy ví dụ Ferry từ nhánh `main`.

## Quy ước

- `modules/ink/src` chỉ dùng thư viện chuẩn của Luau.
- Hành vi tuân theo trình biên dịch và runtime chính thức. Nếu chúng khác với tài liệu của inkle thì lấy chương trình làm chuẩn.
- Nếu bạn thay đổi API công khai, hãy sửa cả `modules/*/index.d.ts`. Mọi thành viên công khai đều cần có chú thích, vì tham chiếu API được tạo từ các chú thích đó.
- Đọc `agent/rules/sources.md` trước khi sao chép hoặc port mã từ dự án khác.
