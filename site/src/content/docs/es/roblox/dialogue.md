---
title: Cuadro de diálogo
description: Muestra turnos con DialogueView y añade sonidos, animaciones y cámaras.
sidebar:
  order: 3
---

`DialogueView` muestra las líneas de un turno una tras otra y después sus opciones. Funciona con ratón, pantalla táctil, teclado y mando, y se adapta a teléfonos, tabletas, computadoras y televisores. Copia el módulo y cámbialo para que encaje en tu juego.

![Una conversación con un capitán en un juego de Roblox, con tres opciones](~/assets/screenshots/game.webp)

![La misma conversación en un teléfono](~/assets/screenshots/game-phone.webp)

## Personajes que hablan

Una etiqueta muestra un nombre encima del texto:

```ink
The ferry leaves soon. # speaker: Captain
```

## Sonidos, animaciones y la cámara

`onLine` recibe cada línea con sus etiquetas cuando aparece, y `onType` cada carácter:

```luau
DialogueView.new({
	parent = playerGui,
	onChoose = choose,
	onLine = function(line)
		for _, tag in line.tags do
			local name = string.match(tag, "^anim: (.*)$")
			if name then
				playAnimation(name)
			end
		end
	end,
	onType = function(line, character)
		if character ~= " " then
			typingSound:Play()
		end
	end,
})
```

`onType` no se llama para el resto de una línea que el jugador completa, ni con el movimiento reducido, en el que el texto aparece de una vez.

## Sin servidor

La vista no depende de `Server` ni de `Client`. Una historia que se ejecuta en el cliente puede mostrar sus líneas con la misma forma de turno:

```luau
view:Show({
	id = 1,
	lines = { { text = "Hello!", tags = { "speaker: Captain" } } },
	choices = { { index = 1, text = "Hi.", tags = {} } },
})
```

Ejecuta una historia en el cliente solo si no tiene efectos duraderos, porque los jugadores pueden cambiar lo que hace su cliente.

Todas las opciones de configuración y los métodos están en la [referencia de la API](../../reference/dialogue-view/).
