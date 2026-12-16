// Teks yang berubah: urutan, siklus, acak, dan kondisi
VAR gold = 0

-> cave

=== cave ===
{Kamu memasuki gua.|Di sini gelap.|Obormu mulai meredup.}
{&Air menetes.|Ada yang bergerak.|Sunyi.}
~ temp found = RANDOM(1, 6)
~ gold += found
Kamu menemukan {found} keping emas {found > 4: di dalam peti tua|di tanah}. {~Beruntung sekali!|Lumayan.|Wah, wah.}
+ {cave < 5} [Cari lebih jauh]
	-> cave
+ [Pergi]
	Kamu pergi membawa {gold} keping emas{gold > 15:, harta yang lumayan besar}.
	-> END
