// Eine Auswahl mit * ist nur einmal möglich. Eine Auswahl mit + bleibt.
VAR coins = 5
VAR ticket = false

Die letzte Fähre des Tages wartet am Anleger. # place: pier
-> pier

=== pier ===
* [Nach dem Leuchtturm fragen]
	„Da hat seit Jahren niemand mehr Licht gemacht“, sagt der Kapitän. # speaker: Kapitän
	-> pier
+ {not ticket} [Ein Ticket für 3 Münzen kaufen]
	~ coins -= 3
	~ ticket = true
	Du hast noch {coins} Münzen.
	-> pier
+ {ticket} [An Bord gehen]
	„Willkommen!“ Das Tau klatscht ins Wasser. # speaker: Kapitän
	-> END
+ [Aufs Meer schauen]
	{Die Wellen sind ruhig.|Neben dir landet eine Möwe.|Es wird dunkel.}
	-> pier
