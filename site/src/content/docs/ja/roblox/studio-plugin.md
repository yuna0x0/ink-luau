---
title: Studio プラグイン
description: Roblox Studio で ink ストーリーの作成、プレビュー、保存を行います。
sidebar:
  order: 1
---

## インストール

1. `rojo build plugin.project.json -o InkStudio.rbxm` でプラグインをビルドします。
2. `InkStudio.rbxm` を Studio のローカルの Plugins フォルダにコピーし、Studio を再起動します。
3. 編集モードで、Plugins ツールバーの **ink** を開きます。

## ストーリーを書く

- サンプルを試すか、**新規**をクリックして新しいストーリーを作るか、**インポート**をクリックして UTF-8 の `.ink` ファイルを選択します。メインファイルと、取り込むファイルすべてを一緒に選択してください。フォルダが違っても、同じファイル名は使えません。
- プラグインは、`main.ink` があればそのファイルから、なければ最初のファイルから始めます。変更するには、タブを選択して**メインに設定**をクリックします。
- 候補をクリックすると挿入されます。下部のメッセージをクリックすると、その行に移動します。カーソルの行と列は、下の隅に表示されます。

## プレビュー

プレビューは、入力が少し止まると更新されます。それまでに選んだ選択肢は保持されます。

- **プレイ**では、開始する knot または stitch を選びます。
- **戻る**で、前の選択肢に戻ります。
- **状態**で、変数を表示します。

プレビューでは、ゲームの関数は使えません。`EXTERNAL` の関数には、[ink のフォールバック](../../guides/game/#external-functions)が使われます。

## 保存

ストーリーのコンパイルが完了したら**保存**をクリックし、次に Studio でプレースを保存します。それまで、変更はメモリ内にしかありません。インポート元のファイルは変更されません。

プロジェクトは、Explorer の `ServerStorage.InkStories` の下にあります。ファイルをダブルクリックすると、ink エディタで開きます。これらのファイルはコードのないモジュールスクリプトなので、プラグインによるスクリプトの追加を許可するよう Studio が求めることがあります。キーでエディタを開くには、**File > Customize Shortcuts** で **ink エディタを開く**にキーを割り当てます。

## ゲームでストーリーを使う

`Stories.read` は、プロジェクトのコンパイル済みのストーリーを返します。これを [`Server`](../games/) または `ink.Story.new` に渡します。

```luau
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local Stories = require(ReplicatedStorage.InkRoblox.Stories)
local json = Stories.read(ServerStorage.InkStories.main)
```

## 言語

プラグインは Studio の言語（**File > Studio Settings** の **Language**）を使います。対応している言語は、ドイツ語、英語、スペイン語、フランス語、インドネシア語、イタリア語、日本語、韓国語、ポーランド語、ポルトガル語（ブラジル）、タイ語、トルコ語、ベトナム語、簡体字中国語、繁体字中国語です。ほかの言語では英語で表示されます。言語を変更したら、Studio を再起動してください。ink コンパイラのメッセージは英語です。
