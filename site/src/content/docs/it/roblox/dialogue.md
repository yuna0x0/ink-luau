---
title: Finestra di dialogo
description: Mostra i turni con DialogueView, e aggiungi suoni, animazioni e inquadrature.
sidebar:
  order: 3
---

`DialogueView` mostra le righe di un turno una dopo l'altra, poi le sue scelte. Funziona con mouse, tocco, tastiera e gamepad, e si adatta a telefoni, tablet, computer e TV. Copia il modulo e modificalo per adattarlo al tuo gioco.

![Una conversazione con un capitano in un gioco Roblox, con tre scelte](~/assets/screenshots/game.webp)

![La stessa conversazione su un telefono](~/assets/screenshots/game-phone.webp)

## Chi parla

Un tag mostra un nome sopra il testo:

```ink
The ferry leaves soon. # speaker: Captain
```

## Suoni, animazioni e telecamera

`onLine` riceve ogni riga con i suoi tag quando compare, e `onType` ogni carattere:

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

`onType` non viene chiamato per il resto di una riga di cui il giocatore chiede la visualizzazione completa, né con il movimento ridotto, dove il testo compare tutto insieme.

## Senza un server

La vista non dipende da `Server` e `Client`. Una storia eseguita sul client può mostrare le sue righe con la stessa struttura di turno:

```luau
view:Show({
	id = 1,
	lines = { { text = "Hello!", tags = { "speaker: Captain" } } },
	choices = { { index = 1, text = "Hi.", tags = {} } },
})
```

Esegui una storia sul client solo se non ha effetti duraturi, perché i giocatori possono cambiare ciò che fa il loro client.

Tutte le opzioni e i metodi sono nel [riferimento API](../../reference/dialogue-view/).
