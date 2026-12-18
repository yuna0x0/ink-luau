---
title: このサイト
description: ドキュメントとプレイグラウンドの開発方法を説明します。
sidebar:
  order: 5
---

このサイトは [Astro](https://astro.build) と [Starlight](https://starlight.astro.build) で作られています。Node 22.12 以降と [pnpm](https://pnpm.io) が必要です。

```sh
cd site
pnpm install
pnpm dev
```

| コマンド | 目的 |
| --- | --- |
| `pnpm dev` | 自分のコンピューターでサイトを実行し、ページの変更を反映する |
| `pnpm build` | サイトを `site/dist` に書き出す |
| `pnpm test` | プレイグラウンドのエンジンを実行し、翻訳と、ビルドしたサイトのリンクを確認する |
| `pnpm run deploy` | サイトをビルド、テスト、公開する。メンテナー用で、先に `pnpm wrangler login` が必要 |

## ページ

- ガイドは `site/src/content/docs` にあります。
- `reference` のページは、`modules/ink/src`、`modules/roblox/src`、`modules/ink/index.d.ts` の型とコメントから `tools/reference.mjs` が生成します。ページではなく、元のコメントを変更してください。`pnpm prepare-files` を実行すると、ページが再生成されます。
- ほかのページへのリンクには、`../../guides/play/` のような相対アドレスを使います。

## 翻訳

サイトの言語は Roblox Studio の言語と同じです。API リファレンスは英語のみです。

- ページは、`site/src/content/docs/ja` のような言語ごとのフォルダにあります。翻訳のないページは英語で表示されます。
- ヘッダー、フッター、プレイグラウンドのテキストは `site/src/content/i18n` にあります。
- プレイグラウンドのストーリーは `site/src/playground/examples` にあります。
- knot や divert などの ink の用語は英語のままにします。コードは、コメントを除いてすべての言語で同じです。
- 英語のページを変更したら、その翻訳も変更してください。`node tools/translations.mjs ja` は、ある言語の見出し、コード、リンク、リストを英語のページと比較します。

翻訳は AI で作成したもので、ネイティブスピーカーによる確認は受けていません。修正を歓迎します。

## プレイグラウンド

`tools/engine.mjs` は、`modules/ink/src` のモジュールと Luau の公式 Web ビルドを 1 つのスクリプトにまとめます。Web ビルドは一度だけダウンロードされ、チェックサムで検証されます。ブラウザのワーカーがこのスクリプトでストーリーをコンパイルしてプレイし、変更のたびに同じ選択肢を選び直します。
