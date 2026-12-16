// tunnel（-> name ->）结束后会回到调用它的地方。函数
// 会返回一个值。
VAR energy = 3

你沿着小路走上山。
-> rest ->
小路越来越陡。
~ energy = lower(energy, 2)
-> rest ->
你到达山顶，还剩 {energy} 点体力。
-> END

=== rest ===
{energy >= 3: 你不需要休息。->->}
阳光下有一块平坦的岩石。
* [坐下]
	~ energy++
	感觉好多了。
* [继续走]
- ->->

=== function lower(value, by) ===
{ value > by:
	~ return value - by
}
~ return 0
