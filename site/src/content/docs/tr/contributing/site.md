---
title: Bu site
description: Belgeler ve deneme alanı üzerinde çalışın.
sidebar:
  order: 5
---

Site, [Astro](https://astro.build) ve [Starlight](https://starlight.astro.build) ile yapılmıştır. Node 22.12 veya daha yeni bir sürüm ve [pnpm](https://pnpm.io) gerektirir.

```sh
cd site
pnpm install
pnpm dev
```

| Komut | Amaç |
| --- | --- |
| `pnpm dev` | Siteyi bilgisayarınızda çalıştırır ve sayfalardaki değişiklikleri izler |
| `pnpm build` | Siteyi `site/dist` içine yazar |
| `pnpm test` | Deneme alanının motorunu çalıştırır, çevirileri ve oluşturulan sitenin bağlantılarını denetler |
| `pnpm run deploy` | Siteyi oluşturur, test eder ve yayımlar. Proje sorumluları içindir, `pnpm wrangler login` sonrasında çalıştırılır |

## Sayfalar

- Kılavuzlar `site/src/content/docs` içindedir.
- `reference` içindeki sayfaları `tools/reference.mjs` yazar. Bunun için `modules/ink/src`, `modules/roblox/src` ve `modules/ink/index.d.ts` içindeki türleri ve yorumları kullanır. Sayfayı değil, oradaki yorumu değiştirin. Sayfaları yeniden yazmak için `pnpm prepare-files` komutunu çalıştırın.
- Diğer sayfalara `../../guides/play/` gibi göreli adreslerle bağlantı verin.

## Çeviriler

Site, Roblox Studio'nun dillerinde sunulur. API başvurusu yalnızca İngilizcedir.

- Sayfalar, `site/src/content/docs/ja` gibi her dile ait bir klasördedir. Çevirisi olmayan bir sayfa İngilizce gösterilir.
- Üst bilginin, alt bilginin ve deneme alanının metinleri `site/src/content/i18n` içindedir.
- Deneme alanının hikâyeleri `site/src/playground/examples` içindedir.
- Knot ve divert gibi ink terimleri İngilizce kalır. Kod, yorumlar dışında tüm dillerde aynıdır.
- İngilizce bir sayfayı değiştirirseniz çevirilerini de değiştirin. `node tools/translations.mjs ja`, bir dilin başlıklarını, kodlarını, bağlantılarını ve listelerini İngilizce sayfalarla karşılaştırır.

Çeviriler yapay zekâ ile yapılmıştır ve anadili konuşurları tarafından gözden geçirilmemiştir. Düzeltmeler memnuniyetle karşılanır.

## Deneme alanı

`tools/engine.mjs`, `modules/ink/src` modüllerini Luau'nun resmî web derlemesiyle tek bir betikte birleştirir. Web derlemesi bir kez indirilir ve bir sağlama toplamıyla doğrulanır. Tarayıcıdaki bir worker, hikâyeyi bu betikle derleyip oynatır ve her değişiklikten sonra seçimleri tekrarlar.
