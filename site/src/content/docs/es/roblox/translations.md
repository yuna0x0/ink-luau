---
title: Traducciones
description: Traduce líneas y opciones con las tablas de localización de Roblox.
sidebar:
  order: 4
---

## Marcar los textos

Dale una clave a una línea o a una opción con la etiqueta `loc`, y pasa sus variables con `arg`:

```ink
You have {coins} coins. # loc: purse # arg coins: {coins}
* [Goodbye. # loc: bye]
```

## Reunirlos

[Compila la historia](../../guides/command-line/) y después escribe una tabla:

```sh
lune run tools/lune/strings story.ink.json strings.csv
```

Una variable es un `{name}` en la tabla, y una traducción puede ponerla en otro lugar de la frase. Añade una columna para cada idioma e importa el archivo como una `LocalizationTable` en Studio. Vuelve a ejecutar el comando después de cambiar la historia: conserva las traducciones.

La [tabla de traducciones de The Last Ferry](https://github.com/yuna0x0/ink-luau/blob/main/example/strings.csv) incluye los 15 idiomas y los argumentos de monedas y viajes.

La demo también usa `ui.talk`, `ui.captain` y `ui.clerk` en los avisos de interacción. Con `translateSpeaker`, `DialogueView` muestra los mismos nombres sobre el diálogo y conserva las etiquetas `speaker` originales para las animaciones.

## Mostrarlos

En el cliente, pasa `translate` al [cuadro de diálogo](../dialogue/):

```luau
local Localisation = require(InkRoblox.Localisation)
local translator = Localisation.getTranslator()

DialogueView.new({
	parent = playerGui,
	onChoose = choose,
	translate = function(item)
		return Localisation.translate(translator, item)
	end,
})
```

`getTranslator` usa el idioma del jugador local y espera a que se carguen las tablas. Un texto sin clave o sin traducción se muestra tal como está en la historia.

En Studio, abre **Test > Player Emulator**, activa **Enable Test Profile** y elige el idioma en **Locale** antes de empezar la prueba. Si cambias de idioma, detén la prueba y vuelve a iniciarla.
