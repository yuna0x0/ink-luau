---
title: Plugin do Studio
description: Trabalhe no plugin e nas traduções dele.
sidebar:
  order: 4
---

## Gerar

```sh
rojo build plugin.project.json -o InkStudio.rbxm
```

Copie o arquivo para a pasta local Plugins do Studio. As partes que não usam as APIs do Studio, como o realce de sintaxe, as sugestões e a prévia, estão em `plugin/core` e têm testes em `tests/authoring.luau`. Verifique o restante manualmente no Studio, nos temas claro e escuro e no menor tamanho de janela.

## Traduzir

Cada idioma é um arquivo em `plugin/core/languages` com as mesmas chaves de `en.luau`.

- Para corrigir uma tradução, altere o arquivo dela.
- Para adicionar um idioma, copie `en.luau`, dê a ele o nome da localidade e adicione-o a `Language.all` em `plugin/core/Language.luau`.
- Mantenha `{name}` nos textos: um valor o substitui.
- Os termos do ink, como knot e divert, permanecem em inglês.

Os testes verificam se cada idioma tem todas as chaves e todos os valores. As traduções foram feitas com IA e não foram revisadas por falantes nativos. Correções são bem-vindas.
