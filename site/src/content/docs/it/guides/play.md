---
title: Giocare una storia
description: Leggi righe e scelte, salva i progressi e mantieni fluido il gioco.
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

I nomi sono quelli del runtime C#, quindi vale anche la guida [Running your ink](https://github.com/inkle/ink/blob/master/Documentation/RunningYourInk.md) di inkle.

## Differenze rispetto a C#

- L'indice della prima scelta è 1. I salvataggi mantengono i numeri di C#, quindi funzionano in entrambi.
- Gli eventi come `onError` sono campi che contengono una sola funzione.
- Un numero Luau senza parte decimale diventa un intero ink. Vedi [Numeri e liste](../values/).
- `EvaluateFunction` restituisce il risultato e il testo stampato.

## Gestire gli errori

Imposta `onError` per ricevere gli errori e gli avvisi della storia. Se manca, `Continue` li segnala con un errore Luau.

```luau
story.onError = function(message, errorType)
	warn(errorType, message)
end
```

Dopo un `"Error"`, il flow attuale della storia si ferma. Dopo un `"Warning"`, prosegue.

## Iniziare da un knot

`ChoosePathString` va a un knot o a uno stitch. Gli argomenti successivi vengono passati ai suoi parametri:

```luau
story:ChoosePathString("shop.counter")
story:ChoosePathString("greet", true, "Mira")
```

## Salvare e caricare

`story.state` contiene i progressi del giocatore:

```luau
local saved = story.state:ToJson()

local story = ink.Story.new(json)
story.state:LoadJson(saved)
```

Il salvataggio contiene le variabili, i conteggi delle visite, i flow e le scelte attuali, ma non la storia stessa. Un salvataggio non valido genera un errore e lascia lo stato com'era.

:::caution
Carica solo salvataggi che provengono dal tuo spazio di archiviazione. Un salvataggio può impostare qualsiasi variabile della storia.
:::

## Limitare il tempo

Una storia può contenere calcoli lunghi o un ciclo senza fine. `ContinueAsync` si ferma dopo un certo numero di millisecondi e prosegue con la stessa riga alla chiamata successiva:

```luau
-- Una volta per frame
if story.canContinue then
	story:ContinueAsync(4)
	if story.asyncContinueComplete then
		print(story.currentText)
	end
end
```

`canContinue` resta vero finché la riga non è completa.

## Flow

I flow sono posizioni separate nella stessa storia che ne condividono le variabili, per esempio due conversazioni contemporanee:

```luau
story:SwitchFlow("radio")
story:ChoosePathString("radio_news")
print(story:Continue())
story:SwitchToDefaultFlow()
```
