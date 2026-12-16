---
title: Compilar una historia
description: Compila código fuente de ink, gestiona los errores e incluye otros archivos.
sidebar:
  order: 1
---

```luau
local compiler = ink.Compiler.new(source, { sourceFilename = "ferry.ink" })
local story = assert(compiler:Compile())
local json = story:ToJson()
```

`Compile` devuelve una [`Story`](../../reference/story/) lista para ejecutarse. `ToJson` devuelve la historia compilada en el formato del compilador oficial, de modo que otros runtimes de ink puedan cargarla.

Todas las opciones de configuración están en la [referencia de la API](../../reference/compiler/#compileroptions).

## Errores y advertencias

Sin una función de gestión de errores, un error en el código fuente se lanza como error de Luau. Con un `errorHandler`, los mensajes llegan a esa función y `Compile` devuelve `nil` después de un error:

```luau
local compiler = ink.Compiler.new(source, {
	sourceFilename = "ferry.ink",
	errorHandler = function(message, severity)
		print(message) -- ERROR: 'ferry.ink' line 4: ...
	end,
})
```

La gravedad es `"Error"`, `"Warning"` o, para una línea `TODO:`, `"Author"`. El compilador se detiene en el primer error.

## Incluir otros archivos

La biblioteca no lee archivos. Para `INCLUDE`, pasa un `fileHandler` con dos métodos:

```luau
local files = {
	["main.ink"] = "INCLUDE shop.ink\n-> shop",
	["shop.ink"] = "=== shop ===\nThe shop is closed.\n-> END",
}

local compiler = ink.Compiler.new(files["main.ink"], {
	sourceFilename = "main.ink",
	fileHandler = {
		-- Convierte el nombre que sigue a INCLUDE en una ruta o clave
		ResolveInkFilename = function(_, name)
			return name
		end,
		LoadInkFileContents = function(_, key)
			return files[key]
		end,
	},
})
```

El [comando `compile`](../command-line/#compile) y el [plugin de Studio](../../roblox/studio-plugin/) lo hacen por ti.

## Contar todas las visitas

La historia compilada solo cuenta las visitas a los knots y stitches cuyo recuento usa la historia. Establece `countAllVisits = true` si el juego lee recuentos con [`VisitCountAtPathString`](../../reference/story-state/#visitcountatpathstring).
