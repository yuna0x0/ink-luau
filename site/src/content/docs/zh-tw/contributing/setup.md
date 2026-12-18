---
title: 環境設定與測試
description: 取得工具、執行測試，並檢查變更。
sidebar:
  order: 1
---

```sh
git clone https://github.com/yuna0x0/ink-luau
cd ink-luau
rokit install
```

[Rokit](https://github.com/rojo-rbx/rokit) 會依照 `rokit.toml` 中的版本安裝工具。

## 執行測試

相同的測試會在三種環境中執行：

```sh
lune run tests/run
luau tests/run.luau
rojo build test.project.json -o test.rbxl
```

在 Roblox Studio 中開啟 `test.rbxl`，按下 Run，然後查看 Output 視窗。

| 測試 | 執行方式 |
| --- | --- |
| 伺服器、用戶端與存檔 | 將 `tests/multiplayer` 建置為地點（place），將 `tests/multiplayer/plugin.project.json` 建置為本機外掛程式，然後在 Studio 中開啟該地點 |
| Wally, pesde, npm | `python3 tools/check-packages.py` (Python 3.11+) |
| roblox-ts | 執行 `pnpm install --frozen-lockfile` 與 `pnpm test:roblox-ts`，然後在 Studio 中執行 `build/ink-roblox-ts.rbxl` |
| 涵蓋率 | `lune run tools/lune/coverage` |

## 檢查變更

```sh
stylua --check modules tests tools/lune plugin example starter site/src
selene modules/ink/src tests tools/lune modules/cli/src plugin/core modules/roblox/src/core
luau-lsp analyze --platform standard --ignore "tests/roblox*.luau" --ignore "tests/multiplayer/**" --ignore "tests/registry/**" modules/ink/src tests plugin/core modules/roblox/src/core
```

CI 會執行這些檢查、Lune 與 Luau 中的測試，並建置所有模型與地點。CI 不會執行 Roblox Studio，因此請在 pull request 中說明你在 Studio 中檢查了哪些項目。

## GitHub 發行檔案

自 `v0.2.0` 的下一個程式庫聯合版本起，請在發行前核對以下 6 個檔案。

- `ink.rbxm`, `InkRoblox.rbxm`, `InkDebugger.rbxm`
- `LICENSE`, `THIRD-PARTY-NOTICES.md`, `SHA256SUMS`

InkStudio 單獨發行。透過 pesde 取得 CLI，從 `main` 分支取得 Ferry 範例。

## 慣例

- `modules/ink/src` 只使用 Luau 標準程式庫。
- 行為依循官方的編譯器與執行階段。如果它們與 inkle 的文件不一致，以程式的行為為準。
- 如果你變更公開 API，也請變更 `modules/*/index.d.ts`。每個公開成員都需要註解，因為 API 參考是由註解產生的。
- 從其他專案複製或移植程式碼之前，請先閱讀 `agent/rules/sources.md`。
