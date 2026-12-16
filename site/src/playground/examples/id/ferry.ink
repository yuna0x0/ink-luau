// Pilihan dengan * hanya dapat diambil sekali. Pilihan dengan + tetap ada.
VAR coins = 5
VAR ticket = false

Feri terakhir hari ini menunggu di dermaga. # place: pier
-> pier

=== pier ===
* [Tanyakan tentang mercusuar]
	“Sudah bertahun-tahun tidak ada yang menyalakannya,” kata kapten. # speaker: Kapten
	-> pier
+ {not ticket} [Beli tiket seharga 3 koin]
	~ coins -= 3
	~ ticket = true
	Koinmu tersisa {coins}.
	-> pier
+ {ticket} [Naik ke kapal]
	“Selamat datang!” Tali tambat tercebur ke air. # speaker: Kapten
	-> END
+ [Pandangi laut]
	{Ombaknya tenang.|Seekor camar hinggap di sampingmu.|Hari mulai gelap.}
	-> pier
