// Uma LIST contém estados ou um conjunto de coisas
LIST kettle = fria, (morna), fervendo
LIST things = xícara, chá, açúcar
VAR tray = ()

-> kitchen

=== kitchen ===
A chaleira está {kettle}. Na bandeja: {tray:{tray}|nada}.
+ {kettle < fervendo} [Aquecer a chaleira]
	~ kettle++
	-> kitchen
+ {tray !? xícara} [Pegar uma xícara]
	~ tray += xícara
	-> kitchen
+ {tray !? chá} [Pegar o chá]
	~ tray += chá
	-> kitchen
+ {tray !? açúcar} [Pegar o açúcar]
	~ tray += açúcar
	-> kitchen
+ {kettle == fervendo && tray ? (xícara, chá)} [Preparar chá]
	Você prepara chá{tray ? açúcar: com açúcar}.
	-> END
