---
title: Comparar con el ink oficial
description: Cómo se prueba el port frente al compilador y al runtime de inkle.
sidebar:
  order: 3
---

El programa oficial en C# compiló y ejecutó las historias de `tests/stories`. Las pruebas comparan el JSON compilado, el texto, las etiquetas, las opciones, los errores y las partidas guardadas de este port con la salida de ese programa.

## Añadir una historia

1. Añade a `tests/stories/cases` una carpeta con un `story.ink`, como las demás.
2. Pon una copia de [ink](https://github.com/inkle/ink) junto a este repositorio, en el commit indicado en `agent/knowledge/upstream.md`.
3. Con el SDK de .NET 8 o posterior, vuelve a generar los resultados esperados:

   ```sh
   cd tools/reference
   dotnet build -c Release
   dotnet bin/Release/net8.0/ink-reference.dll tests ../../tests
   ```

4. Ejecuta las pruebas.

## Seguir una versión nueva de ink

`agent/knowledge/upstream.md` indica el commit portado y contiene los pasos. En resumen: lee los cambios de `ink-engine-runtime` y `compiler` desde ese commit, pórtalos, añade historias para el comportamiento nuevo y vuelve a generar los resultados.
