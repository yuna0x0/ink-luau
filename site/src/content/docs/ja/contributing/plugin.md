---
title: Studio プラグイン
description: プラグインとその翻訳の開発方法を説明します。
sidebar:
  order: 4
---

## ビルド

```sh
rojo build plugin.project.json -o InkStudio.rbxm
```

ファイルを Studio のローカルの Plugins フォルダにコピーします。ハイライト、候補、プレビューなど、Studio の API を使わない部分は `plugin/core` にあり、そのテストは `tests/authoring.luau` にあります。それ以外は Studio で、ライトとダークの両方のテーマと、最小のウィンドウサイズで、手動で確認してください。

## 翻訳

各言語は `plugin/core/languages` にある 1 つのファイルで、キーは `en.luau` と同じです。

- 翻訳を修正するには、その言語のファイルを変更します。
- 言語を追加するには、`en.luau` をコピーしてロケールの名前を付け、`plugin/core/Language.luau` の `Language.all` に追加します。
- テキスト内の `{name}` はそのまま残してください。この部分は値に置き換えられます。
- knot や divert などの ink の用語は英語のままにします。

テストでは、すべての言語にすべてのキーと値があることを確認します。翻訳は AI で作成したもので、ネイティブスピーカーによる確認は受けていません。修正を歓迎します。
