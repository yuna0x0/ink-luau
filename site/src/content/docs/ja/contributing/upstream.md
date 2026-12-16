---
title: 公式 ink との比較
description: この移植版を inkle のコンパイラとランタイムに照らしてテストする方法を説明します。
sidebar:
  order: 3
---

`tests/stories` のストーリーは、公式の C# プログラムでコンパイルし、プレイしたものです。テストでは、この移植版のコンパイル済み JSON、テキスト、タグ、選択肢、エラー、セーブデータを、公式プログラムの出力と比較します。

## ストーリーを追加する

1. `tests/stories/cases` にフォルダを追加し、ほかと同じように `story.ink` を置きます。
2. [ink](https://github.com/inkle/ink) のコピーをこのリポジトリの隣に置き、`agent/knowledge/upstream.md` に書かれたコミットに合わせます。
3. .NET 8 SDK 以降を使って、期待される結果を再生成します。

   ```sh
   cd tools/reference
   dotnet build -c Release
   dotnet bin/Release/net8.0/ink-reference.dll tests ../../tests
   ```

4. テストを実行します。

## ink の新しいバージョンに追従する

`agent/knowledge/upstream.md` に、移植元のコミットと手順が書かれています。要約すると、そのコミット以降の `ink-engine-runtime` と `compiler` の変更を読み、移植し、新しい動作のストーリーを追加して、結果を再生成します。
