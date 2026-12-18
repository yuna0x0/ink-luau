---
title: Este site
description: Trabalhe na documentação e no playground.
sidebar:
  order: 5
---

O site é feito com [Astro](https://astro.build) e [Starlight](https://starlight.astro.build). Ele precisa do Node 22.12 ou posterior e do [pnpm](https://pnpm.io).

```sh
cd site
pnpm install
pnpm dev
```

| Comando | Finalidade |
| --- | --- |
| `pnpm dev` | Executa o site no seu computador e acompanha as alterações das páginas |
| `pnpm build` | Grava o site em `site/dist` |
| `pnpm test` | Executa o motor do playground e verifica as traduções e os links do site gerado |
| `pnpm run deploy` | Gera, testa e publica o site. Para mantenedores, depois de `pnpm wrangler login` |

## Páginas

- Os guias estão em `site/src/content/docs`.
- As páginas em `reference` são escritas por `tools/reference.mjs` a partir dos tipos e comentários em `modules/ink/src`, `modules/roblox/src` e `modules/ink/index.d.ts`. Altere o comentário ali, não a página. Execute `pnpm prepare-files` para escrevê-las novamente.
- Crie links para outras páginas com endereços relativos, como `../../guides/play/`.

## Traduções

O site tem os idiomas do Roblox Studio. A referência da API está apenas em inglês.

- As páginas ficam em uma pasta para cada idioma, como `site/src/content/docs/ja`. Uma página sem tradução é mostrada em inglês.
- Os textos do cabeçalho, do rodapé e do playground estão em `site/src/content/i18n`.
- As histórias do playground estão em `site/src/playground/examples`.
- Os termos do ink, como knot e divert, permanecem em inglês. O código é o mesmo em todos os idiomas, exceto pelos comentários.
- Se você alterar uma página em inglês, altere também as traduções dela. `node tools/translations.mjs ja` compara os títulos, o código, os links e as listas de um idioma com as páginas em inglês.

As traduções foram feitas com IA e não foram revisadas por falantes nativos. Correções são bem-vindas.

## Playground

`tools/engine.mjs` junta os módulos de `modules/ink/src` com a versão web oficial do Luau em um único script. A versão web é baixada uma vez e conferida com uma soma de verificação. Um worker no navegador compila e executa a história com esse script e repete as escolhas depois de cada alteração.
