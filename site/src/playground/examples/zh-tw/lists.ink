// LIST 可以表示狀態，也可以表示一組事物
LIST kettle = cold, (warm), boiling
LIST things = cup, tea, sugar
VAR tray = ()

-> kitchen

=== kitchen ===
水壺裡的水{kettle == cold:是冷的}{kettle == warm:是溫的}{kettle == boiling:燒開了}。托盤上{tray:有|什麼都沒有}{tray ? cup:杯子}{tray ? tea:{tray ? cup:、}茶葉}{tray ? sugar:{tray ? cup or tray ? tea:、}糖}。
+ {kettle < boiling} [加熱水壺]
	~ kettle++
	-> kitchen
+ {tray !? cup} [拿杯子]
	~ tray += cup
	-> kitchen
+ {tray !? tea} [拿茶葉]
	~ tray += tea
	-> kitchen
+ {tray !? sugar} [拿糖]
	~ tray += sugar
	-> kitchen
+ {kettle == boiling && tray ? (cup, tea)} [泡茶]
	你泡了一杯{tray ? sugar:加糖的}茶。
	-> END
