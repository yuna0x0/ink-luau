// A LIST holds states, or a set of things
LIST kettle = cold, (warm), boiling
LIST things = cup, tea, sugar
VAR tray = ()

-> kitchen

=== kitchen ===
The kettle is {kettle}. On the tray: {tray:{tray}|nothing}.
+ {kettle < boiling} [Heat the kettle]
	~ kettle++
	-> kitchen
+ {tray !? cup} [Take a cup]
	~ tray += cup
	-> kitchen
+ {tray !? tea} [Take the tea]
	~ tray += tea
	-> kitchen
+ {tray !? sugar} [Take the sugar]
	~ tray += sugar
	-> kitchen
+ {kettle == boiling && tray ? (cup, tea)} [Make tea]
	You make tea{tray ? sugar:, with sugar}.
	-> END
