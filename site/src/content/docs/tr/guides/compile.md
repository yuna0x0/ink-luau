---
title: Hikâye derleme
description: ink kaynağını derleyin, hataları işleyin ve başka dosyaları dahil edin.
sidebar:
  order: 1
---

```luau
local compiler = ink.Compiler.new(source, { sourceFilename = "ferry.ink" })
local story = assert(compiler:Compile())
local json = story:ToJson()
```

`Compile`, oynatılmaya hazır bir [`Story`](../../reference/story/) döndürür. `ToJson`, derlenmiş hikâyeyi resmî derleyicinin biçiminde döndürür; böylece diğer ink çalışma zamanları da onu yükleyebilir.

Tüm ayarlar [API başvurusunda](../../reference/compiler/#compileroptions) yer alır.

## Hatalar ve uyarılar

İşleyici yoksa kaynaktaki bir hata, Luau hatası olarak verilir. `errorHandler` varsa iletiler ona gider ve `Compile` bir hatadan sonra `nil` döndürür:

```luau
local compiler = ink.Compiler.new(source, {
	sourceFilename = "ferry.ink",
	errorHandler = function(message, severity)
		print(message) -- ERROR: 'ferry.ink' line 4: ...
	end,
})
```

Önem derecesi `"Error"`, `"Warning"` veya bir `TODO:` satırı için `"Author"` olur. Derleyici ilk hatada durur.

## Başka dosyaları dahil etme

Kütüphane dosya okumaz. `INCLUDE` için iki yöntemi olan bir `fileHandler` verin:

```luau
local files = {
	["main.ink"] = "INCLUDE shop.ink\n-> shop",
	["shop.ink"] = "=== shop ===\nThe shop is closed.\n-> END",
}

local compiler = ink.Compiler.new(files["main.ink"], {
	sourceFilename = "main.ink",
	fileHandler = {
		-- INCLUDE sonrasındaki adı bir yola veya anahtara çevirir
		ResolveInkFilename = function(_, name)
			return name
		end,
		LoadInkFileContents = function(_, key)
			return files[key]
		end,
	},
})
```

[`compile` komutu](../command-line/#compile) ve [Studio eklentisi](../../roblox/studio-plugin/) bunu sizin yerinize yapar.

## Tüm ziyaretleri sayma

Derlenmiş hikâye, yalnızca ziyaret sayısını hikâyenin kullandığı knot ve stitch'lerin ziyaretlerini sayar. Oyun, sayıları [`VisitCountAtPathString`](../../reference/story-state/#visitcountatpathstring) ile okuyorsa `countAllVisits = true` ayarını kullanın.
