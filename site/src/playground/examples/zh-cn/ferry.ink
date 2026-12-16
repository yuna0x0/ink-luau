// 使用 * 的选项只能选一次。使用 + 的选项会一直保留。
VAR coins = 5
VAR ticket = false

今天的最后一班渡轮停在码头边。 # place: pier
-> pier

=== pier ===
* [询问灯塔的事]
	“已经好几年没有人点亮它了。”船长说。 # speaker: 船长
	-> pier
+ {not ticket} [花 3 枚硬币买船票]
	~ coins -= 3
	~ ticket = true
	你还剩 {coins} 枚硬币。
	-> pier
+ {ticket} [上船]
	“欢迎！”缆绳落入水中，溅起水花。 # speaker: 船长
	-> END
+ [看海]
	{海面风平浪静。|一只海鸥落在你身旁。|天色渐渐暗了。}
	-> pier
