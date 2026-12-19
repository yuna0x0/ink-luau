---
title: Komut satırı
description: Lune ile hikâyeleri derleyin ve çevrilecek metinleri toplayın.
sidebar:
  order: 5
---

**Bir Lune projesinde**

```sh
pesde add yuna0x0/ink_cli --target lune --dev --alias ink-luau
pesde install
ink-luau compile -o story.json story.ink
ink-luau strings story.json strings.csv
```

Depoda [Lune](https://lune-org.github.io/docs) için iki komut vardır. Bunları `rokit install` sonrasında deponun klasöründe çalıştırın.

## compile

Bir ink dosyasını JSON'a derler.

```sh
lune run tools/lune/compile ferry.ink
lune run tools/lune/compile -c -o story.json ferry.ink
```

| Seçenek | Anlamı |
| --- | --- |
| `-o PATH` | Çıktı dosyası. Varsayılan: girdi dosyasının adına `.json` eklenir |
| `-c`, `--count-all-visits` | Tüm knot, stitch, seçenek ve gather ziyaretlerini sayar |

`INCLUDE`, ana dosyanın klasörüne göredir ve bu klasörün dışına çıkamaz.

Kaynak dosyalar UTF-8'dir. Satır sonları LF veya CRLF olabilir ve baştaki bayt sıra işareti (BOM) kabul edilir. Derleyici, `INCLUDE` ile yüklenenler de dahil olmak üzere bayt sırası işareti olan UTF-16 ve UTF-32 dosyalarını da okur.

## strings

Derlenmiş bir hikâyenin metinlerini Roblox'un yerelleştirme sistemi için bir tabloda toplar.

```sh
lune run tools/lune/strings story.ink.json strings.csv
```

Hikâyeyi değiştirdikten sonra komutu yeniden çalıştırın: dosyadaki çeviriler korunur. Bkz. [Çeviriler](../../roblox/translations/).
