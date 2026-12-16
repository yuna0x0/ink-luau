// Testo che cambia: una sequenza, un ciclo, un'estrazione casuale e una condizione
VAR gold = 0

-> cave

=== cave ===
{Entri nella grotta.|Qui è buio.|La tua torcia si sta affievolendo.}
{&Si sente gocciolare.|Qualcosa si muove.|Silenzio.}
~ temp found = RANDOM(1, 6)
~ gold += found
Trovi {found} {found > 1:monete|moneta} d'oro {found > 4: in un vecchio forziere|per terra}. {~Che fortuna!|Niente male.|Bene, bene.}
+ {cave < 5} [Continua a cercare]
	-> cave
+ [Esci]
	Te ne vai con {gold} {gold > 1:monete|moneta} d'oro{gold > 15:, una piccola fortuna}.
	-> END
