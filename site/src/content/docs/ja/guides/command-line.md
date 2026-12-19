---
title: コマンドライン
description: Lune でストーリーをコンパイルし、翻訳するテキストを集めます。
sidebar:
  order: 5
---

**Lune プロジェクトから**

```sh
pesde add yuna0x0/ink_cli --target lune --dev --alias ink-luau
pesde install
ink-luau compile -o story.json story.ink
ink-luau strings story.json strings.csv
```

リポジトリには、[Lune](https://lune-org.github.io/docs) 用のコマンドが 2 つあります。`rokit install` を実行した後、リポジトリのフォルダで実行してください。

## compile

ink ファイルを JSON にコンパイルします。

```sh
lune run tools/lune/compile ferry.ink
lune run tools/lune/compile -c -o story.json ferry.ink
```

| オプション | 意味 |
| --- | --- |
| `-o PATH` | 出力ファイル。デフォルトは、入力ファイルの名前に `.json` を付けたもの |
| `-c`、`--count-all-visits` | すべての knot、stitch、選択肢、gather の訪問回数を数える |

`INCLUDE` のパスはメインファイルのフォルダからの相対パスです。そのフォルダの外は指定できません。

ソースファイルは UTF-8 です。改行コードは LF と CRLF のどちらでもよく、先頭のバイトオーダーマーク (BOM) も受け付けます。コンパイラーは、`INCLUDE` で読み込むファイルも含め、バイトオーダーマーク付きの UTF-16 と UTF-32 にも対応しています。

## strings

コンパイル済みのストーリーのテキストを、Roblox のローカライズ用のテーブルに集めます。

```sh
lune run tools/lune/strings story.ink.json strings.csv
```

ストーリーを変更したら、もう一度実行してください。ファイル内の翻訳は保持されます。[翻訳](../../roblox/translations/)をご覧ください。
