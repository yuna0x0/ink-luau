// tunnel(-> name ->)은 호출한 곳으로 돌아온다.
// 함수는 값을 반환한다.
VAR energy = 3

산으로 오르는 길을 따라간다.
-> rest ->
길이 더 가팔라진다.
~ energy = lower(energy, 2)
-> rest ->
체력이 {energy}만큼 남은 채로 정상에 도착한다.
-> END

=== rest ===
{energy >= 3: 쉴 필요가 없다. ->->}
햇볕 아래 평평한 바위가 있다.
* [앉는다]
	~ energy++
	조금 나아졌다.
* [계속 간다]
- ->->

=== function lower(value, by) ===
{ value > by:
	~ return value - by
}
~ return 0
