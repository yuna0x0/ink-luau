// Un choix avec * ne peut être fait qu’une fois. Un choix avec + reste.
VAR coins = 5
VAR ticket = false

Le dernier ferry de la journée attend à quai. # place: pier
-> pier

=== pier ===
* [Poser une question sur le phare]
	« Personne ne l’a allumé depuis des années », dit le capitaine. # speaker: Capitaine
	-> pier
+ {not ticket} [Acheter un billet pour 3 pièces]
	~ coins -= 3
	~ ticket = true
	Il vous reste {coins} pièces.
	-> pier
+ {ticket} [Monter à bord]
	« Bienvenue ! » L’amarre tombe dans l’eau avec un plouf. # speaker: Capitaine
	-> END
+ [Regarder la mer]
	{Les vagues sont calmes.|Une mouette se pose à côté de vous.|La nuit tombe.}
	-> pier
