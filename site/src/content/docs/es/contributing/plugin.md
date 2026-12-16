---
title: Plugin de Studio
description: Trabaja en el plugin y en sus traducciones.
sidebar:
  order: 4
---

## Generar

```sh
rojo build plugin.project.json -o InkStudio.rbxm
```

Copia el archivo en la carpeta local Plugins de Studio. Las partes que no usan las API de Studio, como el resaltado, las sugerencias y la vista previa, están en `plugin/core` y tienen pruebas en `tests/authoring.luau`. Comprueba el resto a mano en Studio, con el tema claro y el oscuro y con el tamaño de ventana más pequeño.

## Traducir

Cada idioma es un archivo en `plugin/core/languages` con las mismas claves que `en.luau`.

- Para corregir una traducción, cambia su archivo.
- Para añadir un idioma, copia `en.luau`, ponle el nombre de la configuración regional y añádelo a `Language.all` en `plugin/core/Language.luau`.
- Conserva `{name}` en los textos: un valor lo sustituye.
- Los términos de ink, como knot y divert, se dejan en inglés.

Las pruebas comprueban que cada idioma tenga todas las claves y todos los valores. Las traducciones se hicieron con IA y no las han revisado hablantes nativos. Las correcciones son bienvenidas.
