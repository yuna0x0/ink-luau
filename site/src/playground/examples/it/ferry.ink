// Una scelta con * si può fare una volta sola. Una scelta con + rimane.
VAR coins = 5
VAR ticket = false

L'ultimo traghetto della giornata è fermo al molo. # place: pier
-> pier

=== pier ===
* [Chiedi del faro]
	«Sono anni che nessuno lo accende», dice il capitano. # speaker: Capitano
	-> pier
+ {not ticket} [Compra un biglietto per 3 monete]
	~ coins -= 3
	~ ticket = true
	Ti restano {coins} monete.
	-> pier
+ {ticket} [Sali a bordo]
	«Ti do il benvenuto!» La cima cade in acqua con un tonfo. # speaker: Capitano
	-> END
+ [Guarda il mare]
	{Le onde sono calme.|Un gabbiano si posa accanto a te.|Si sta facendo buio.}
	-> pier
