---
title: Plugin de Studio
description: Escribe, previsualiza y guarda historias de ink en Roblox Studio.
sidebar:
  order: 1
---

## Instalar

1. Genera el plugin con `rojo build plugin.project.json -o InkStudio.rbxm`.
2. Copia `InkStudio.rbxm` en la carpeta local Plugins de Studio y reinicia Studio.
3. En el modo de edición, abre **ink** en la barra de herramientas Plugins.

## Escribir una historia

- Prueba el ejemplo, haz clic en **Nuevo** para crear una historia o en **Importar** para seleccionar archivos `.ink` en UTF-8. Selecciona juntos el archivo principal y todos los archivos que incluye. Los nombres de archivo no pueden repetirse, aunque estén en carpetas distintas.
- El plugin empieza con `main.ink` si existe. Si no, empieza con el primer archivo. Para cambiarlo, selecciona una pestaña y haz clic en **Hacer principal**.
- Las pestañas son los archivos abiertos. **×** cierra una pestaña, y el archivo sigue en el proyecto. El botón de lista situado antes de las pestañas muestra todos los archivos del proyecto. Abre allí un archivo o haz clic en **Renombrar** o **Eliminar**. Un doble clic en una pestaña también cambia el nombre de su archivo. Un archivo eliminado desaparece del place al guardar.
- **+** añade un archivo, con su línea `INCLUDE` en el archivo principal. Al renombrar o eliminar un archivo también cambian las líneas que lo incluyen. El archivo principal no se puede eliminar.
- Haz clic en una sugerencia para insertarla, y en un mensaje de la parte inferior para ir a su línea. La línea y la columna del cursor están en la esquina inferior.

## Vista previa

La vista previa se actualiza tras una pausa al escribir y conserva las elecciones hechas hasta el momento.

- **Jugar** permite elegir un knot o un stitch desde el que empezar.
- **Volver** regresa a una elección anterior.
- **Estado** muestra las variables.

La vista previa no tiene las funciones del juego. Una función `EXTERNAL` usa su [función alternativa en ink](../../guides/game/#external-functions).

## Guardar

Haz clic en **Guardar** cuando la historia se haya compilado y después guarda el place (lugar) en Studio. Hasta entonces, los cambios solo están en la memoria. Los archivos que importaste no cambian.

El proyecto está en el Explorer, dentro de `ServerStorage.InkStories`. Haz doble clic en uno de sus archivos para abrirlo en el editor de ink. Los archivos son module scripts sin código, por lo que Studio puede pedirte que permitas al plugin añadir scripts. Para abrir el editor con una tecla, asigna una a **Abrir el editor de ink** en **File > Customize Shortcuts**.

## Usar la historia en un juego

`Stories.read` devuelve la historia compilada de un proyecto, para [`Server`](../games/) o para `ink.Story.new`:

```luau
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local Stories = require(ReplicatedStorage.InkRoblox.Stories)
local json = Stories.read(ServerStorage.InkStories.main)
```

## Idioma

El plugin usa el idioma de Studio (**File > Studio Settings**, **Language**): alemán, inglés, español, francés, indonesio, italiano, japonés, coreano, polaco, portugués de Brasil, tailandés, turco, vietnamita, y chino simplificado y tradicional. Con otros idiomas se muestra en inglés. Reinicia Studio después de un cambio. Los mensajes del compilador de ink están en inglés.
