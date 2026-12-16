// Tunnel (-> name ->), çağrıldığı yere geri döner. Fonksiyon
// bir değer döndürür.
VAR energy = 3

Patikadan dağa tırmanıyorsun.
-> rest ->
Patika dikleşiyor.
~ energy = lower(energy, 2)
-> rest ->
Zirveye ulaşıyorsun. Kalan enerjin: {energy}.
-> END

=== rest ===
{energy >= 3: Dinlenmen gerekmiyor. ->->}
Güneşin altında düz bir kaya var.
* [Otur]
	~ energy++
	İyi geldi.
* [Devam et]
- ->->

=== function lower(value, by) ===
{ value > by:
	~ return value - by
}
~ return 0
