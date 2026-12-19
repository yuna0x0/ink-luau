---
title: Rojo と他のエディター
description: ink ファイルをディスクに置き、他のエディターで編集して、Rojo でプレースにビルドします。
sidebar:
  order: 6
---
エディターのプロジェクトは `ServerStorage > InkStories` にあるフォルダです。[Rojo](https://rojo.space) のプロジェクトは同じフォルダをファイルからビルドできるので、ストーリーを他のエディターで書けます。

## ファイル

```text
default.project.json
main.ink.json
story/main.ink
story/chapter.ink
```

1 つのストーリーの ink ファイルは 1 つのフォルダに置いてください。`INCLUDE chapter.ink` はファイルを名前で探します。

ファイルは UTF-8 で保存してください。改行コードは LF と CRLF のどちらでもよく、先頭のバイトオーダーマーク (BOM) も受け付けます。Rojo は他のエンコーディングのテキストファイルを拒否します。

## プロジェクトファイル

```json
{
	"name": "story",
	"syncRules": [
		{ "pattern": "*.ink", "use": "text", "suffix": "" },
		{ "pattern": "*.ink.json", "use": "text", "suffix": ".ink.json" }
	],
	"tree": {
		"$className": "DataModel",
		"ServerStorage": {
			"InkStories": {
				"$className": "Folder",
				"$attributes": { "InkStoriesRoot": true },
				"Story": {
					"$className": "Folder",
					"$attributes": { "InkProject": true, "InkProjectVersion": 1, "InkMain": "main.ink" },
					"Sources": { "$path": "story" },
					"Compiled": { "$path": "main.ink.json" }
				}
			}
		}
	}
}
```

- `"suffix": ""` は各ファイルの名前に `.ink` を残します。指定しないと Rojo はオブジェクトに `main` と `chapter` という名前を付け、エディターはプロジェクトを開けません。
- `InkMain` はメインファイルの名前です。
- `Compiled` はゲームが実行するストーリーです。この項目がない場合、プレースには ink ファイルだけが入ります。エディターでプロジェクトを開き、**プロジェクトをプレースに保存** を選ぶとストーリーがビルドされます。

## ビルド

```sh
ink-luau compile -o main.ink.json story/main.ink
rojo build -o game.rbxl
```

最初のコマンドは[コマンドライン](../../guides/command-line/)で説明しています。ファイルを変更したら、両方をもう一度実行してください。

Studio のエディターから保存したストーリーはプレースを変更し、ファイルは変更しません。

## ライブ同期

```sh
rojo serve
```

Studio で Rojo プラグインを接続します。ファイルに保存した変更はプレースに反映され、エディターで開いているプロジェクトもそれに追従します。エディターで保存していないテキストは残ります。同じファイルがエディターとディスクの両方で変更された場合、エディターはテキストをローカルの下書きとして保持します。

プロジェクトを開いている間は、このような変更のあとにエディターが新しいビルドを `Compiled` に書き込みます。Studio はこれを 1 つの手順として元に戻せます。ビルドは保存済みのファイルから作られます。エディターの未保存のテキストは含まれません。コンパイルできないファイルの場合、保存済みのビルドはそのままです。この動作をオフにするには、エディターの設定で **外部の変更後に再ビルド** のチェックを外します。

ステータス **保存済み。ゲームは前のビルドを使用** は、`Compiled` が ink ファイルより古いことを示します。コンパイルコマンドをもう一度実行してください。プロジェクトファイルに `Compiled` の項目がない場合は、**プロジェクトをプレースに保存** を選びます。

Rojo は接続時に、エディターが保存した内容をファイルの内容で上書きします。残したい変更はファイルに加えてください。プロジェクトファイルに `Compiled` の項目がある場合は、これも対象です。
