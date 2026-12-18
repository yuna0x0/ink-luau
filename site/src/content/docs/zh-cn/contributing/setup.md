---
title: 环境设置和测试
description: 获取工具、运行测试，并检查更改。
sidebar:
  order: 1
---

```sh
git clone https://github.com/yuna0x0/ink-luau
cd ink-luau
rokit install
```

[Rokit](https://github.com/rojo-rbx/rokit) 会按照 `rokit.toml` 中的版本安装工具。

## 运行测试

相同的测试会在三种环境中运行：

```sh
lune run tests/run
luau tests/run.luau
rojo build test.project.json -o test.rbxl
```

在 Roblox Studio 中打开 `test.rbxl`，点击 Run，然后查看 Output 窗口。

| 测试 | 运行方式 |
| --- | --- |
| 服务器、客户端和存档 | 将 `tests/multiplayer` 构建为地点（place），将 `tests/multiplayer/plugin.project.json` 构建为本地插件，然后在 Studio 中打开该地点 |
| Wally, pesde, npm | `python3 tools/check-packages.py` (Python 3.11+) |
| roblox-ts | 运行 `pnpm install --frozen-lockfile` 和 `pnpm test:roblox-ts`，然后在 Studio 中运行 `build/ink-roblox-ts.rbxl` |
| 覆盖率 | `lune run tools/lune/coverage` |

## 检查更改

```sh
stylua --check modules tests tools/lune plugin example starter site/src
selene modules/ink/src tests tools/lune modules/cli/src plugin/core modules/roblox/src/core
luau-lsp analyze --platform standard --ignore "tests/roblox*.luau" --ignore "tests/multiplayer/**" --ignore "tests/registry/**" modules/ink/src tests plugin/core modules/roblox/src/core
```

CI 会运行这些检查、Lune 和 Luau 中的测试，并构建所有模型和地点。CI 不会运行 Roblox Studio，因此请在拉取请求中说明你在 Studio 中检查了哪些内容。

## GitHub 发布文件

对于 `v0.2.0` 之后的库联合版本，请在发布前核对以下 6 个文件。

- `ink.rbxm`, `InkRoblox.rbxm`, `InkDebugger.rbxm`
- `LICENSE`, `THIRD-PARTY-NOTICES.md`, `SHA256SUMS`

InkStudio 单独发布。通过 pesde 获取 CLI，从 `main` 分支获取 Ferry 示例。

## 约定

- `modules/ink/src` 只使用 Luau 标准库。
- 行为遵循官方的编译器和运行时。如果它们与 inkle 的文档不一致，以程序的行为为准。
- 如果你更改公开 API，也请更改 `modules/*/index.d.ts`。每个公开成员都需要注释，因为 API 参考是由注释生成的。
- 从其他项目复制或移植代码之前，请先阅读 `agent/rules/sources.md`。
