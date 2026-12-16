// 使用 * 的選項只能選一次。使用 + 的選項會一直保留。
VAR coins = 5
VAR ticket = false

今天的最後一班渡輪停在碼頭邊。 # place: pier
-> pier

=== pier ===
* [詢問燈塔的事]
	「已經好幾年沒有人點亮它了。」船長說。 # speaker: 船長
	-> pier
+ {not ticket} [花 3 枚硬幣買船票]
	~ coins -= 3
	~ ticket = true
	你還剩 {coins} 枚硬幣。
	-> pier
+ {ticket} [上船]
	「歡迎！」纜繩落入水中，濺起水花。 # speaker: 船長
	-> END
+ [看海]
	{海面風平浪靜。|一隻海鷗落在你身旁。|天色漸漸暗了。}
	-> pier
