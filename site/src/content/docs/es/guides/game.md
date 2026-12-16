---
title: Conectar una historia con un juego
description: Llama al juego desde la historia, y lee o cambia la historia desde el juego.
sidebar:
  order: 3
---

| Para | Usa |
| --- | --- |
| Llamar al juego desde la historia | [Funciones externas](#external-functions) |
| Indicar cómo se presenta una línea | [Etiquetas](#tags) |
| Compartir valores | [Variables](#variables) |
| Preguntar algo a la historia | [Funciones de la historia](#functions-of-the-story) |

## Funciones externas

Declara la función en la historia. Una función de ink con el mismo nombre es su función alternativa (fallback), para los lugares donde no está el juego, como una vista previa:

```ink
EXTERNAL give(item)

* [Take the key]
	~ give("Key")
	You take the key.
- -> END

=== function give(item)
~ return
```

Vincula la función de Luau antes del primer `Continue`:

```luau
story:BindExternalFunction("give", function(item)
	table.insert(backpack, item)
end)
```

La función recibe los argumentos directamente y puede devolver un número, un texto, un booleano o una lista. No debe ceder la ejecución (yield), porque la historia está en mitad de un paso.

### Funciones sin efectos

La historia se ejecuta un poco más allá de la línea que muestra, para averiguar si el texto siguiente pertenece a la misma línea. Por defecto, una función externa no se llama por adelantado. Pasa `true` como último argumento para una función que solo devuelve un valor. Entonces se puede llamar antes y más de una vez:

```luau
story:BindExternalFunction("coins", function()
	return player.coins
end, true)
```

Usa el valor por defecto para todo lo que cambie el juego.

### Funciones alternativas

Establece `story.allowExternalFunctionFallbacks = true` para usar las funciones de ink en todo lo que no esté vinculado. De lo contrario, el primer `Continue` da un error si falta una función.

## Etiquetas

`currentTags` contiene las etiquetas de la línea actual, `choice.tags` las de una opción y `globalTags` las del principio de la historia. Una etiqueta es texto sin un formato fijo. Uno habitual es un nombre con un valor:

```ink
The door opens. # sound: door # speaker: Narrator
```

```luau
for _, tag in story.currentTags do
	local key, value = string.match(tag, "^(%w+): (.*)$")
	if key == "sound" then
		playSound(value)
	end
end
```

Las etiquetas pueden contener valores de la historia, como `# mood: {mood}`.

## Variables

```luau
story.variablesState.health = 10
print(story.variablesState.health)

story:ObserveVariable("health", function(name, value)
	updateHealthBar(value)
end)
```

Solo se pueden asignar u observar las variables que la historia declara con `VAR` o `LIST`. Un observador se llama una vez después de `Continue`, con el último valor.

## Funciones de la historia

```luau
local result, text = story:EvaluateFunction("price", "sword")
```

Esto llama a `=== function price(item)` de la historia. El segundo valor es el texto que imprimió la función.

## Seguridad

- Una historia solo puede llamar a las funciones que el juego vincula. El runtime no ejecuta código de una historia ni de una partida guardada, y no busca variables globales por su nombre.
- Comprueba los argumentos de una función que tenga un efecto duradero, igual que con cualquier otra entrada.
- En un juego multijugador, ejecuta la historia en el servidor. Consulta [Juegos de Roblox](../../roblox/games/).
