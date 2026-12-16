---
title: Resmî ink ile karşılaştırma
description: Portun, inkle'ın derleyicisine ve çalışma zamanına göre nasıl test edildiği.
sidebar:
  order: 3
---

`tests/stories` içindeki hikâyeler resmî C# programıyla derlenmiş ve oynatılmıştır. Testler, bu portun derlenmiş JSON'unu, metinlerini, etiketlerini, seçeneklerini, hatalarını ve kayıtlarını o programın çıktısıyla karşılaştırır.

## Hikâye ekleme

1. `tests/stories/cases` içine, diğerleri gibi `story.ink` dosyası olan bir klasör ekleyin.
2. [ink](https://github.com/inkle/ink) deposunun bir kopyasını, `agent/knowledge/upstream.md` dosyasında belirtilen commit'te, bu deponun yanına koyun.
3. Beklenen sonuçları .NET 8 SDK veya daha yeni bir sürümle yeniden oluşturun:

   ```sh
   cd tools/reference
   dotnet build -c Release
   dotnet bin/Release/net8.0/ink-reference.dll tests ../../tests
   ```

4. Testleri çalıştırın.

## Yeni bir ink sürümünü izleme

`agent/knowledge/upstream.md`, port edilen commit'i ve adımları içerir. Kısaca: `ink-engine-runtime` ve `compiler` klasörlerinde bu commit'ten sonra yapılan değişiklikleri okuyun, bunları port edin, yeni davranış için hikâyeler ekleyin ve sonuçları yeniden oluşturun.
