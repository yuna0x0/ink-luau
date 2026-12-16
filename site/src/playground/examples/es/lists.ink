// Una LIST contiene estados o un conjunto de cosas
LIST kettle = fría, (tibia), hirviendo
LIST things = taza, té, azúcar
VAR tray = ()

-> kitchen

=== kitchen ===
La tetera está {kettle}. En la bandeja: {tray:{tray}|nada}.
+ {kettle < hirviendo} [Calentar la tetera]
	~ kettle++
	-> kitchen
+ {tray !? taza} [Sacar una taza]
	~ tray += taza
	-> kitchen
+ {tray !? té} [Sacar el té]
	~ tray += té
	-> kitchen
+ {tray !? azúcar} [Sacar el azúcar]
	~ tray += azúcar
	-> kitchen
+ {kettle == hirviendo && tray ? (taza, té)} [Preparar té]
	Preparas té{tray ? azúcar: con azúcar}.
	-> END
