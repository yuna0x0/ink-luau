---
title: Rojo y otros editores
description: Mantén los archivos de ink en el disco, edítalos en otro editor y constrúyelos en un lugar con Rojo.
sidebar:
  order: 6
---
Un proyecto del editor es una carpeta en `ServerStorage > InkStories`. Un proyecto de [Rojo](https://rojo.space) puede construir la misma carpeta a partir de archivos, de modo que puedas escribir la historia en otro editor.

## Archivos

```text
default.project.json
main.ink.json
story/main.ink
story/chapter.ink
```

Mantén los archivos de ink de una historia en una sola carpeta. `INCLUDE chapter.ink` encuentra un archivo por su nombre.

Guarda los archivos como UTF-8. Los finales de línea pueden ser LF o CRLF, y se acepta una marca de orden de bytes (BOM) al principio. Rojo rechaza un archivo de texto en otra codificación.

## Archivo de proyecto

```json
{
	"name": "story",
	"syncRules": [
		{ "pattern": "*.ink", "use": "text", "suffix": "" },
		{ "pattern": "*.ink.json", "use": "text", "suffix": ".ink.json" }
	],
	"tree": {
		"$className": "DataModel",
		"ServerStorage": {
			"InkStories": {
				"$className": "Folder",
				"$attributes": { "InkStoriesRoot": true },
				"Story": {
					"$className": "Folder",
					"$attributes": { "InkProject": true, "InkProjectVersion": 1, "InkMain": "main.ink" },
					"Sources": { "$path": "story" },
					"Compiled": { "$path": "main.ink.json" }
				}
			}
		}
	}
}
```

- `"suffix": ""` conserva `.ink` en el nombre de cada archivo. Sin él, Rojo llama a los objetos `main` y `chapter`, y el editor no puede abrir el proyecto.
- `InkMain` es el nombre del archivo principal.
- `Compiled` es la historia que ejecuta el juego. Sin esta entrada, el lugar solo tiene los archivos de ink: abre el proyecto en el editor y elige **Guardar proyecto en el lugar** para construir la historia.

## Construcción

```sh
ink-luau compile -o main.ink.json story/main.ink
rojo build -o game.rbxl
```

El primer comando se describe en [Línea de comandos](../../guides/command-line/). Vuelve a ejecutar ambos después de cambiar los archivos.

Una historia que guardas desde el editor en Studio cambia el lugar y no los archivos.

## Sincronización en vivo

```sh
rojo serve
```

Conecta el plugin de Rojo en Studio. Un cambio que guardas en un archivo llega al lugar, y un proyecto abierto en el editor lo sigue. El texto que no has guardado en el editor se conserva. Si el mismo archivo cambió en el editor y en el disco, el editor conserva tu texto como borrador local.

Mientras el proyecto está abierto, el editor también escribe una versión nueva en `Compiled` después de un cambio así, como un paso que Studio puede deshacer. La versión se crea a partir de los archivos guardados. El texto sin guardar del editor no forma parte de ella. Los archivos que no compilan dejan la versión guardada como está. Para desactivarlo, desmarca **Reconstruir tras cambios externos** en los ajustes del editor.

El estado **Guardado. El juego usa la versión anterior.** significa que `Compiled` es más antiguo que los archivos de ink. Vuelve a ejecutar el comando de compilación. Si el archivo de proyecto no tiene la entrada `Compiled`, elige **Guardar proyecto en el lugar**.

Cuando Rojo se conecta, escribe los archivos sobre lo que guardó el editor. Haz en los archivos los cambios que quieras conservar. Esto incluye `Compiled` cuando el archivo de proyecto tiene una entrada para él.
