// Değişen metin: sıralı, döngülü, rastgele ve koşullu
VAR gold = 0

-> cave

=== cave ===
{Mağaraya giriyorsun.|Burası karanlık.|Meşalenin ışığı zayıflıyor.}
{&Su damlıyor.|Bir şey kıpırdıyor.|Sessizlik.}
~ temp found = RANDOM(1, 6)
~ gold += found
{found > 4:Eski bir sandıkta|Yerde} {found} altın buluyorsun. {~Şanslısın!|Fena değil.|Vay vay.}
+ {cave < 5} [Aramaya devam et]
	-> cave
+ [Çık]
	Mağaradan {gold} altınla{gold > 15:, yani küçük bir servetle} çıkıyorsun.
	-> END
