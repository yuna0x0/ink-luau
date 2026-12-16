// Lựa chọn có dấu * chỉ chọn được một lần. Lựa chọn có dấu + thì vẫn còn.
VAR coins = 5
VAR ticket = false

Chuyến phà cuối cùng trong ngày đang đợi ở bến. # place: pier
-> pier

=== pier ===
* [Hỏi về ngọn hải đăng]
	“Bao năm nay chẳng có ai thắp đèn cả”, thuyền trưởng nói. # speaker: Thuyền trưởng
	-> pier
+ {not ticket} [Mua vé với giá 3 đồng xu]
	~ coins -= 3
	~ ticket = true
	Bạn còn lại {coins} đồng xu.
	-> pier
+ {ticket} [Lên phà]
	“Chào mừng!” Sợi dây neo rơi tõm xuống nước. # speaker: Thuyền trưởng
	-> END
+ [Ngắm biển]
	{Sóng biển êm ả.|Một con mòng biển đậu xuống cạnh bạn.|Trời đang tối dần.}
	-> pier
