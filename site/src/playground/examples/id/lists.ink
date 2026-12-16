// LIST menyimpan status, atau kumpulan benda
LIST kettle = dingin, (hangat), mendidih
LIST things = cangkir, teh, gula
VAR tray = ()

-> kitchen

=== kitchen ===
Air di ketel {kettle}. Di atas nampan: {tray:{tray}|kosong}.
+ {kettle < mendidih} [Panaskan ketel]
	~ kettle++
	-> kitchen
+ {tray !? cangkir} [Ambil cangkir]
	~ tray += cangkir
	-> kitchen
+ {tray !? teh} [Ambil teh]
	~ tray += teh
	-> kitchen
+ {tray !? gula} [Ambil gula]
	~ tray += gula
	-> kitchen
+ {kettle == mendidih && tray ? (cangkir, teh)} [Seduh teh]
	Kamu menyeduh teh{tray ? gula: dengan gula}.
	-> END
