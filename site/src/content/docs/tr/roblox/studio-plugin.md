---
title: Studio eklentisi
description: Roblox Studio'da ink hikâyeleri yazın, önizleyin ve kaydedin.
sidebar:
  order: 1
---

## Kurulum

1. Eklentiyi `rojo build plugin.project.json -o InkStudio.rbxm` ile oluşturun.
2. `InkStudio.rbxm` dosyasını Studio'nun yerel Plugins klasörüne kopyalayın ve Studio'yu yeniden başlatın.
3. Düzenleme modunda, Plugins araç çubuğundaki **ink** düğmesine tıklayın.

## Hikâye yazma

- Örneği deneyin, yeni bir hikâye için **Yeni** düğmesine tıklayın veya UTF-8 biçimindeki `.ink` dosyalarını seçmek için **İçe Aktar** düğmesine tıklayın. Ana dosyayı ve dahil ettiği tüm dosyaları birlikte seçin. Dosya adları, farklı klasörlerde olsalar bile benzersiz olmalıdır.
- Eklenti, varsa `main.ink` ile, yoksa ilk dosyayla başlar. Bunu değiştirmek için bir sekme seçin ve **Ana dosya yap** düğmesine tıklayın.
- Sekmeler açık dosyalardır. **×** bir sekmeyi kapatır, dosya projede kalır. Sekmelerin önündeki liste düğmesi projenin tüm dosyalarını gösterir. Oradan bir dosya açın veya **Yeniden adlandır** ya da **Sil** düğmesine tıklayın. Bir sekmeye çift tıklamak da dosyasını yeniden adlandırır. Silinen dosya, kaydettiğinizde place'ten kalkar.
- **+**, ana dosyadaki `INCLUDE` satırıyla birlikte bir dosya ekler. Bir dosyayı yeniden adlandırmak veya silmek, onu dahil eden satırları da değiştirir. Ana dosya silinemez.
- Eklemek için bir öneriye, satırına gitmek için alttaki bir iletiye tıklayın. İmlecin satırı ve sütunu alt köşede gösterilir.

## Önizleme

Önizleme, yazmaya kısa bir ara verdiğinizde güncellenir ve o ana kadar yapılan seçimleri korur.

- **Oyna**, başlanacak knot veya stitch'i seçer.
- **Geri**, önceki bir seçime döner.
- **Durum**, değişkenleri gösterir.

Önizlemede oyunun fonksiyonları yoktur. Bir `EXTERNAL` fonksiyonu [ink'teki yedeğini](../../guides/game/#external-functions) kullanır.

## Kaydetme

Hikâye derlendikten sonra **Kaydet** düğmesine tıklayın, ardından place'i Studio'da kaydedin. O zamana kadar değişiklikler yalnızca bellekte kalır. İçe aktardığınız dosyalar değişmez.

Proje, Explorer'da `ServerStorage.InkStories` altındadır. Dosyalarından birini ink düzenleyicisinde açmak için çift tıklayın. Dosyalar kod içermeyen modül betikleridir, bu nedenle Studio, eklentinin betik eklemesine izin vermenizi isteyebilir. Düzenleyiciyi bir tuşla açmak için **File > Customize Shortcuts** menüsünde **ink düzenleyicisini aç** eylemine bir tuş atayın.

## Hikâyeyi oyunda kullanma

`Stories.read`, bir projenin derlenmiş hikâyesini döndürür. Bu hikâye [`Server`](../games/) veya `ink.Story.new` ile kullanılır:

```luau
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local Stories = require(ReplicatedStorage.InkRoblox.Stories)
local json = Stories.read(ServerStorage.InkStories.main)
```

## Dil

Eklenti, Studio'nun dilini kullanır (**File > Studio Settings**, **Language**): Almanca, İngilizce, İspanyolca, Fransızca, Endonezce, İtalyanca, Japonca, Korece, Lehçe, Brezilya Portekizcesi, Tayca, Türkçe, Vietnamca, Basitleştirilmiş Çince ve Geleneksel Çince. Diğer dillerde İngilizce gösterilir. Değişiklikten sonra Studio'yu yeniden başlatın. ink derleyicisinin iletileri İngilizcedir.
