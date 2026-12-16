// Eine LIST enthält Zustände oder eine Menge von Dingen
LIST kettle = kalt, (warm), kochend
LIST things = Tasse, Tee, Zucker
VAR tray = ()

-> kitchen

=== kitchen ===
Wasser im Kessel: {kettle}. Auf dem Tablett: {tray:{tray}|nichts}.
+ {kettle < kochend} [Den Kessel erhitzen]
	~ kettle++
	-> kitchen
+ {tray !? Tasse} [Eine Tasse nehmen]
	~ tray += Tasse
	-> kitchen
+ {tray !? Tee} [Den Tee nehmen]
	~ tray += Tee
	-> kitchen
+ {tray !? Zucker} [Den Zucker nehmen]
	~ tray += Zucker
	-> kitchen
+ {kettle == kochend && tray ? (Tasse, Tee)} [Tee kochen]
	Du kochst Tee{tray ? Zucker: mit Zucker}.
	-> END
