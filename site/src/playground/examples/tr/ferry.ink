// * ile yazılan seçenek bir kez seçilebilir. + ile yazılan seçenek kalır.
VAR coins = 5
VAR ticket = false

Günün son feribotu iskelede bekliyor. # place: pier
-> pier

=== pier ===
* [Deniz fenerini sor]
	“Yıllardır kimse yakmadı,” diyor kaptan. # speaker: Kaptan
	-> pier
+ {not ticket} [3 jetona bilet al]
	~ coins -= 3
	~ ticket = true
	{coins} jetonun kaldı.
	-> pier
+ {ticket} [Feribota bin]
	“Hoş geldin!” Halat şap diye suya düşüyor. # speaker: Kaptan
	-> END
+ [Denizi seyret]
	{Dalgalar sakin.|Yanına bir martı konuyor.|Hava kararıyor.}
	-> pier
