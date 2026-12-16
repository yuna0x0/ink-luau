// LIST przechowuje stany albo zbiór rzeczy
LIST kettle = zimna, (ciepła), wrząca
LIST things = filiżanka, herbata, cukier
VAR tray = ()

-> kitchen

=== kitchen ===
Woda w czajniku jest {kettle}. Na tacy: {tray:{tray}|pusto}.
+ {kettle < wrząca} [Podgrzej wodę]
	~ kettle++
	-> kitchen
+ {tray !? filiżanka} [Weź filiżankę]
	~ tray += filiżanka
	-> kitchen
+ {tray !? herbata} [Weź herbatę]
	~ tray += herbata
	-> kitchen
+ {tray !? cukier} [Weź cukier]
	~ tray += cukier
	-> kitchen
+ {kettle == wrząca && tray ? (filiżanka, herbata)} [Zaparz herbatę]
	Zaparzasz herbatę{tray ? cukier: z cukrem}.
	-> END
