// Du texte qui change : une suite, un cycle, un tirage au sort et une condition
VAR gold = 0

-> cave

=== cave ===
{Vous entrez dans la grotte.|Il fait sombre ici.|Votre torche faiblit.}
{&De l’eau goutte.|Quelque chose bouge.|Silence.}
~ temp found = RANDOM(1, 6)
~ gold += found
Vous trouvez {found} pièce{found > 1:s} d’or {found > 4: dans un vieux coffre|par terre}. {~Quelle chance !|Pas mal.|Tiens, tiens.}
+ {cave < 5} [Explorer plus loin]
	-> cave
+ [Partir]
	Vous repartez avec {gold} pièce{gold > 1:s} d’or{gold > 15:, une petite fortune}.
	-> END
