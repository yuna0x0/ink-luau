// * 선택지는 한 번만 고를 수 있다. + 선택지는 계속 남는다.
VAR coins = 5
VAR ticket = false

오늘의 마지막 나룻배가 부두에서 기다린다. # place: pier
-> pier

=== pier ===
* [등대에 대해 묻는다]
	“몇 년째 아무도 불을 켜지 않았지.” 선장이 말한다. # speaker: 선장
	-> pier
+ {not ticket} [동전 3개로 표를 산다]
	~ coins -= 3
	~ ticket = true
	동전이 {coins}개 남았다.
	-> pier
+ {ticket} [배에 오른다]
	“어서 오게!” 밧줄이 물속으로 첨벙 떨어진다. # speaker: 선장
	-> END
+ [바다를 바라본다]
	{파도가 잔잔하다.|갈매기 한 마리가 옆에 내려앉는다.|날이 어두워지고 있다.}
	-> pier
