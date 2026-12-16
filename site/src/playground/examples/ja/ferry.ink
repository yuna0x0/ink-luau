// * の選択肢は一度だけ選べる。+ の選択肢は残る。
VAR coins = 5
VAR ticket = false

今日最後の渡し船が桟橋で待っている。 # place: pier
-> pier

=== pier ===
* [灯台について尋ねる]
	「もう何年も明かりがともっていない」と船長は言う。 # speaker: 船長
	-> pier
+ {not ticket} [コイン3枚で切符を買う]
	~ coins -= 3
	~ ticket = true
	残りのコインは{coins}枚だ。
	-> pier
+ {ticket} [船に乗る]
	「ようこそ！」ロープが水しぶきを上げて海に落ちる。 # speaker: 船長
	-> END
+ [海を眺める]
	{波は穏やかだ。|カモメがすぐそばに降り立つ。|暗くなってきた。}
	-> pier
