// LIST は状態、または物の集まりを表す
LIST kettle = cold, (warm), boiling
LIST things = cup, tea, sugar
VAR tray = ()

-> kitchen

=== kitchen ===
{kettle:
	- cold: やかんの水は冷たい。<>
	- warm: やかんのお湯はぬるい。<>
	- boiling: やかんのお湯は沸いている。<>
}
お盆の上：{tray ? cup:「カップ」}{tray ? tea:「茶葉」}{tray ? sugar:「砂糖」}{not tray:なし}
+ {kettle < boiling} [やかんを火にかける]
	~ kettle++
	-> kitchen
+ {tray !? cup} [カップを取る]
	~ tray += cup
	-> kitchen
+ {tray !? tea} [茶葉を取る]
	~ tray += tea
	-> kitchen
+ {tray !? sugar} [砂糖を取る]
	~ tray += sugar
	-> kitchen
+ {kettle == boiling && tray ? (cup, tea)} [お茶をいれる]
	{tray ? sugar:砂糖入りの}お茶をいれる。
	-> END
