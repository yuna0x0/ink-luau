// LIST, durumları veya bir nesne kümesini tutar
LIST kettle = soğuk, (ılık), kaynıyor
LIST things = fincan, çay, şeker
VAR tray = ()

-> kitchen

=== kitchen ===
Çaydanlıktaki su {kettle}. Tepside: {tray:{tray}|hiçbir şey yok}.
+ {kettle < kaynıyor} [Suyu ısıt]
	~ kettle++
	-> kitchen
+ {tray !? fincan} [Fincan al]
	~ tray += fincan
	-> kitchen
+ {tray !? çay} [Çayı al]
	~ tray += çay
	-> kitchen
+ {tray !? şeker} [Şekeri al]
	~ tray += şeker
	-> kitchen
+ {kettle == kaynıyor && tray ? (fincan, çay)} [Çay yap]
	{tray ? şeker:Şekerli çay|Çay} yapıyorsun.
	-> END
