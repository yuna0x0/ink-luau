// LIST 可以表示状态，也可以表示一组事物
LIST kettle = cold, (warm), boiling
LIST things = cup, tea, sugar
VAR tray = ()

-> kitchen

=== kitchen ===
水壶里的水{kettle == cold:是冷的}{kettle == warm:是温的}{kettle == boiling:烧开了}。托盘上{tray:有|什么都没有}{tray ? cup:杯子}{tray ? tea:{tray ? cup:、}茶叶}{tray ? sugar:{tray ? cup or tray ? tea:、}糖}。
+ {kettle < boiling} [加热水壶]
	~ kettle++
	-> kitchen
+ {tray !? cup} [拿杯子]
	~ tray += cup
	-> kitchen
+ {tray !? tea} [拿茶叶]
	~ tray += tea
	-> kitchen
+ {tray !? sugar} [拿糖]
	~ tray += sugar
	-> kitchen
+ {kettle == boiling && tray ? (cup, tea)} [泡茶]
	你泡了一杯{tray ? sugar:加糖的}茶。
	-> END
