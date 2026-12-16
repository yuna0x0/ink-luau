// LIST เก็บสถานะหรือชุดของสิ่งต่าง ๆ
LIST kettle = cold, (warm), boiling
LIST things = cup, tea, sugar
VAR tray = ()

-> kitchen

=== kitchen ===
น้ำในกา{kettle == cold:เย็น}{kettle == warm:อุ่น}{kettle == boiling:เดือดแล้ว} บนถาด: {tray:{tray ? cup:ถ้วย }{tray ? tea:ชา }{tray ? sugar:น้ำตาล}|ว่างเปล่า}
+ {kettle < boiling} [ต้มน้ำ]
	~ kettle++
	-> kitchen
+ {tray !? cup} [หยิบถ้วย]
	~ tray += cup
	-> kitchen
+ {tray !? tea} [หยิบชา]
	~ tray += tea
	-> kitchen
+ {tray !? sugar} [หยิบน้ำตาล]
	~ tray += sugar
	-> kitchen
+ {kettle == boiling && tray ? (cup, tea)} [ชงชา]
	คุณชงชา{tray ? sugar:ใส่น้ำตาล}
	-> END
