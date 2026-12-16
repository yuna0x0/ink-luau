---
title: セットアップとテスト
description: ツールを用意し、テストを実行して、変更を確認します。
sidebar:
  order: 1
---

```sh
git clone https://github.com/yuna0x0/ink-luau
cd ink-luau
rokit install
```

[Rokit](https://github.com/rojo-rbx/rokit) は、`rokit.toml` に書かれたバージョンのツールをインストールします。

## テストを実行する

同じテストを 3 つの環境で実行します。

```sh
lune run tests/run
luau tests/run.luau
rojo build test.project.json -o test.rbxl
```

Roblox Studio で `test.rbxl` を開き、Run を押して、Output ウィンドウを確認します。

| テスト | 実行方法 |
| --- | --- |
| サーバー、クライアント、セーブデータ | `tests/multiplayer` をプレースとして、`tests/multiplayer/plugin.project.json` をローカルプラグインとしてビルドし、Studio でプレースを開く |
| roblox-ts | `pnpm install --frozen-lockfile` と `pnpm test:roblox-ts` を実行し、次に Studio で `build/ink-roblox-ts.rbxl` を実行する |
| カバレッジ | `lune run tools/lune/coverage` |

## 変更を確認する

```sh
stylua --check src tests tools/lune plugin roblox example site/src
selene src tests tools/lune plugin/core roblox/core
luau-lsp analyze --platform standard --ignore "tests/roblox*.luau" --ignore "tests/multiplayer/**" src tests plugin/core roblox/core
```

CI では、これらのチェック、Lune と Luau でのテスト、すべてのモデルとプレースのビルドを実行します。Roblox Studio は実行しないため、Studio で確認した内容をプルリクエストに書いてください。

## 規約

- `src` では、Luau の標準ライブラリだけを使います。
- 動作は公式のコンパイラとランタイムに合わせます。inkle のドキュメントと異なる場合は、プログラムの動作を優先します。
- 公開 API を変更する場合は、`index.d.ts` も変更してください。API リファレンスはコメントから生成されるため、すべての公開メンバーにコメントが必要です。
- ほかのプロジェクトのコードをコピーまたは移植する前に、`agent/rules/sources.md` を読んでください。
