// Une LIST contient des états ou un ensemble de choses
LIST kettle = froide, (tiède), bouillante
LIST things = tasse, thé, sucre
VAR tray = ()

-> kitchen

=== kitchen ===
L’eau de la bouilloire est {kettle}. Sur le plateau : {tray:{tray}|rien}.
+ {kettle < bouillante} [Faire chauffer l’eau]
	~ kettle++
	-> kitchen
+ {tray !? tasse} [Prendre une tasse]
	~ tray += tasse
	-> kitchen
+ {tray !? thé} [Prendre le thé]
	~ tray += thé
	-> kitchen
+ {tray !? sucre} [Prendre le sucre]
	~ tray += sucre
	-> kitchen
+ {kettle == bouillante && tray ? (tasse, thé)} [Préparer le thé]
	Vous préparez du thé{tray ? sucre:, avec du sucre}.
	-> END
