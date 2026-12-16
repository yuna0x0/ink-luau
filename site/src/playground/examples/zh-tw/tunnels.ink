// tunnel（-> name ->）結束後會回到呼叫它的地方。函式
// 會傳回一個值。
VAR energy = 3

你沿著小徑走上山。
-> rest ->
小徑越來越陡。
~ energy = lower(energy, 2)
-> rest ->
你抵達山頂，還剩 {energy} 點體力。
-> END

=== rest ===
{energy >= 3: 你不需要休息。->->}
陽光下有一塊平坦的岩石。
* [坐下]
	~ energy++
	感覺好多了。
* [繼續走]
- ->->

=== function lower(value, by) ===
{ value > by:
	~ return value - by
}
~ return 0
