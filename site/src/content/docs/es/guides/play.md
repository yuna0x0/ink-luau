---
title: Ejecutar una historia
description: Lee líneas y opciones, guarda el progreso y mantén la fluidez del juego.
sidebar:
  order: 2
---

```luau
local story = ink.Story.new(json)

while story.canContinue do
	local line = story:Continue()
	print(line, story.currentTags)
end
for _, choice in story.currentChoices do
	print(choice.index, choice.text, choice.tags)
end
story:ChooseChoiceIndex(1)
```

Los nombres son los del runtime de C#, por lo que [Running your ink](https://github.com/inkle/ink/blob/master/Documentation/RunningYourInk.md), de inkle, también es válido.

## Diferencias con C#

- El índice de la primera opción es 1. Las partidas guardadas conservan los números de C#, de modo que funcionan en ambos runtimes.
- Los eventos como `onError` son campos que contienen una función.
- Un número entero de Luau se convierte en un entero de ink. Consulta [Números y listas](../values/).
- `EvaluateFunction` devuelve el resultado y el texto impreso.

## Gestionar los errores

Asigna `onError` para recibir los errores y las advertencias de la historia. Sin esta función, `Continue` lanza un error de Luau por ellos.

```luau
story.onError = function(message, errorType)
	warn(errorType, message)
end
```

Después de un `"Error"`, el flow actual de la historia se detiene. Después de un `"Warning"`, continúa.

## Empezar en un knot

`ChoosePathString` va a un knot o a un stitch. Los demás argumentos se pasan a sus parámetros:

```luau
story:ChoosePathString("shop.counter")
story:ChoosePathString("greet", true, "Mira")
```

## Guardar y cargar

`story.state` es el progreso del jugador:

```luau
local saved = story.state:ToJson()

local story = ink.Story.new(json)
story.state:LoadJson(saved)
```

La partida guardada contiene las variables, los recuentos de visitas, los flows y las opciones actuales, pero no la historia en sí. Una partida guardada no válida lanza un error y deja el estado como estaba.

:::caution
Carga solo partidas guardadas que procedan de tu propio almacenamiento. Una partida guardada puede asignar cualquier variable de la historia.
:::

## Limitar el tiempo

Una historia puede tener cálculos largos o un bucle sin fin. `ContinueAsync` se detiene después de un número de milisegundos y sigue con la misma línea en la siguiente llamada:

```luau
-- Una vez por fotograma
if story.canContinue then
	story:ContinueAsync(4)
	if story.asyncContinueComplete then
		print(story.currentText)
	end
end
```

`canContinue` sigue siendo verdadero hasta que la línea está completa.

## Flows

Los flows (flujos) son posiciones separadas en la misma historia que comparten sus variables, por ejemplo, dos conversaciones al mismo tiempo:

```luau
story:SwitchFlow("radio")
story:ChoosePathString("radio_news")
print(story:Continue())
story:SwitchToDefaultFlow()
```
