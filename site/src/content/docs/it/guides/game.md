---
title: Collegare una storia a un gioco
description: Chiama il gioco dalla storia, e leggi o modifica la storia dal gioco.
sidebar:
  order: 3
---

| Per | Usa |
| --- | --- |
| Chiamare il gioco dalla storia | Le [funzioni esterne](#external-functions) |
| Indicare come presentare una riga | I [tag](#tags) |
| Condividere valori | Le [variabili](#variables) |
| Interrogare la storia | Le [funzioni della storia](#functions-of-the-story) |

## Funzioni esterne

Dichiara la funzione nella storia. Una funzione ink con lo stesso nome è il suo fallback, per i contesti in cui il gioco non c'è, come un'anteprima:

```ink
EXTERNAL give(item)

* [Take the key]
	~ give("Key")
	You take the key.
- -> END

=== function give(item)
~ return
```

Collega la funzione Luau prima del primo `Continue`:

```luau
story:BindExternalFunction("give", function(item)
	table.insert(backpack, item)
end)
```

La funzione riceve direttamente gli argomenti e può restituire un numero, un testo, un booleano o una lista. Non deve sospendersi (yield), perché la storia è nel mezzo di un passo.

### Funzioni senza effetti

La storia viene eseguita un po' in anticipo rispetto alla riga mostrata, per sapere se il testo successivo appartiene alla stessa riga. Per impostazione predefinita, una funzione esterna non viene chiamata in anticipo. Passa `true` come ultimo argomento per una funzione che restituisce soltanto un valore. In questo caso può essere chiamata prima e più di una volta:

```luau
story:BindExternalFunction("coins", function()
	return player.coins
end, true)
```

Usa l'impostazione predefinita per tutto ciò che modifica il gioco.

### Fallback

Imposta `story.allowExternalFunctionFallbacks = true` per usare le funzioni ink per tutto ciò che non è collegato. Altrimenti il primo `Continue` dà un errore se manca una funzione.

## Tag

`currentTags` contiene i tag della riga attuale, `choice.tags` quelli di una scelta, `globalTags` quelli all'inizio della storia. Un tag è un testo senza una forma fissa. Una forma comune è un nome con un valore:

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

I tag possono contenere valori della storia, per esempio `# mood: {mood}`.

## Variabili

```luau
story.variablesState.health = 10
print(story.variablesState.health)

story:ObserveVariable("health", function(name, value)
	updateHealthBar(value)
end)
```

Si possono impostare o osservare solo le variabili che la storia dichiara con `VAR` o `LIST`. Un osservatore viene chiamato una volta dopo `Continue`, con l'ultimo valore.

## Funzioni della storia

```luau
local result, text = story:EvaluateFunction("price", "sword")
```

Questo codice chiama `=== function price(item)` della storia. Il secondo valore è il testo stampato dalla funzione.

## Sicurezza

- Una storia può chiamare solo le funzioni collegate dal gioco. Il runtime non esegue codice proveniente da una storia o da un salvataggio, e non cerca variabili globali di Luau per nome.
- Controlla gli argomenti di una funzione che ha un effetto duraturo, come fai con ogni altro input.
- In un gioco multigiocatore, esegui la storia sul server. Vedi [Giochi Roblox](../../roblox/games/).
