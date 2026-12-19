---
title: Rojo ve diğer düzenleyiciler
description: ink dosyalarını diskte tutun, başka bir düzenleyicide düzenleyin ve Rojo ile bir yere oluşturun.
sidebar:
  order: 6
---
Düzenleyicinin bir projesi, `ServerStorage > InkStories` içindeki bir klasördür. Bir [Rojo](https://rojo.space) projesi aynı klasörü dosyalardan oluşturabilir, böylece hikâyeyi başka bir düzenleyicide yazabilirsiniz.

## Dosyalar

```text
default.project.json
main.ink.json
story/main.ink
story/chapter.ink
```

Bir hikâyenin ink dosyalarını tek bir klasörde tutun. `INCLUDE chapter.ink` bir dosyayı adına göre bulur.

Dosyaları UTF-8 olarak kaydedin. Satır sonları LF veya CRLF olabilir ve baştaki bayt sıra işareti (BOM) kabul edilir. Rojo, başka bir kodlamadaki metin dosyasını reddeder.

## Proje dosyası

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

- `"suffix": ""`, her dosyanın adında `.ink` uzantısını korur. Bu olmadan Rojo nesneleri `main` ve `chapter` olarak adlandırır ve düzenleyici projeyi açamaz.
- `InkMain`, ana dosyanın adıdır.
- `Compiled`, oyunun çalıştırdığı hikâyedir. Bu girdi olmadan yerde yalnızca ink dosyaları bulunur: projeyi düzenleyicide açın ve hikâyeyi oluşturmak için **Projeyi yere kaydet** seçeneğini kullanın.

## Oluşturma

```sh
ink-luau compile -o main.ink.json story/main.ink
rojo build -o game.rbxl
```

İlk komut [Komut satırı](../../guides/command-line/) sayfasında açıklanır. Dosyalar değiştikten sonra ikisini de yeniden çalıştırın.

Studio'daki düzenleyiciden kaydettiğiniz bir hikâye dosyaları değil, yeri değiştirir.

## Canlı eşitleme

```sh
rojo serve
```

Studio'da Rojo eklentisini bağlayın. Bir dosyaya kaydettiğiniz değişiklik yere ulaşır ve düzenleyicide açık olan proje onu izler. Düzenleyicide kaydetmediğiniz metin korunur. Aynı dosya hem düzenleyicide hem diskte değiştiyse düzenleyici metninizi yerel taslak olarak saklar.

Proje açıkken düzenleyici, böyle bir değişiklikten sonra `Compiled` değerine yeni bir sürüm de yazar. Bu, Studio'nun geri alabileceği tek bir adımdır. Sürüm, kayıtlı dosyalardan oluşturulur. Düzenleyicideki kaydedilmemiş metin buna dahil değildir. Derlenmeyen dosyalar kayıtlı sürümü olduğu gibi bırakır. Bunu kapatmak için düzenleyici ayarlarında **Dış değişikliklerden sonra yeniden oluştur** seçeneğinin işaretini kaldırın.

**Kaydedildi. Oyun önceki sürümü kullanıyor.** durumu, `Compiled` değerinin ink dosyalarından eski olduğunu gösterir. Derleme komutunu yeniden çalıştırın. Proje dosyasında `Compiled` girdisi yoksa **Projeyi yere kaydet** seçeneğini kullanın.

Rojo bağlandığında, düzenleyicinin kaydettiklerinin üzerine dosyaları yazar. Korumak istediğiniz değişiklikleri dosyalarda yapın. Proje dosyasında `Compiled` için bir girdi varsa bu da buna dahildir.
