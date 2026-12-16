---
title: Studio eklentisi
description: Eklenti ve çevirileri üzerinde çalışın.
sidebar:
  order: 4
---

## Oluşturma

```sh
rojo build plugin.project.json -o InkStudio.rbxm
```

Dosyayı Studio'nun yerel Plugins klasörüne kopyalayın. Vurgulama, öneriler ve önizleme gibi Studio API'lerini kullanmayan bölümler `plugin/core` içindedir ve testleri `tests/authoring.luau` dosyasındadır. Geri kalanını Studio'da, açık ve koyu temada ve en küçük pencere boyutunda elle denetleyin.

## Çeviri

Her dil, `plugin/core/languages` içinde `en.luau` ile aynı anahtarlara sahip bir dosyadır.

- Bir çeviriyi düzeltmek için o dilin dosyasını değiştirin.
- Dil eklemek için `en.luau` dosyasını kopyalayın, kopyaya yerel ayarın adını verin ve onu `plugin/core/Language.luau` içindeki `Language.all` listesine ekleyin.
- Metindeki `{name}` ifadesini koruyun: yerine bir değer gelir.
- Knot ve divert gibi ink terimleri İngilizce kalır.

Testler, her dilde tüm anahtarların ve değerlerin bulunduğunu denetler. Çeviriler yapay zekâ ile yapılmıştır ve anadili konuşurları tarafından gözden geçirilmemiştir. Düzeltmeler memnuniyetle karşılanır.
