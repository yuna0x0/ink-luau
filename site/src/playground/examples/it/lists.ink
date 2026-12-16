// Una LIST contiene degli stati o un insieme di cose
LIST kettle = fredda, (tiepida), bollente
LIST things = tazza, tè, zucchero
VAR tray = ()

-> kitchen

=== kitchen ===
L'acqua nel bollitore è {kettle}. Sul vassoio: {tray:{tray}|niente}.
+ {kettle < bollente} [Scalda l'acqua]
	~ kettle++
	-> kitchen
+ {tray !? tazza} [Prendi una tazza]
	~ tray += tazza
	-> kitchen
+ {tray !? tè} [Prendi il tè]
	~ tray += tè
	-> kitchen
+ {tray !? zucchero} [Prendi lo zucchero]
	~ tray += zucchero
	-> kitchen
+ {kettle == bollente && tray ? (tazza, tè)} [Prepara il tè]
	Prepari il tè{tray ? zucchero:, con lo zucchero}.
	-> END
