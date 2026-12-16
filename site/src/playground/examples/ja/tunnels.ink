// tunnel（-> name ->）は、呼び出した場所に戻る。
// 関数は値を返す。
VAR energy = 3

山道を登っていく。
-> rest ->
道が険しくなる。
~ energy = lower(energy, 2)
-> rest ->
頂上に着いた。残りの体力は{energy}だ。
-> END

=== rest ===
{energy >= 3:休む必要はない。->->}
日なたに平らな岩がある。
* [腰を下ろす]
	~ energy++
	少し楽になった。
* [先へ進む]
- ->->

=== function lower(value, by) ===
{ value > by:
	~ return value - by
}
~ return 0
