// Văn bản thay đổi: tuần tự, xoay vòng, ngẫu nhiên và điều kiện
VAR gold = 0

-> cave

=== cave ===
{Bạn bước vào hang.|Ở đây tối om.|Ngọn đuốc của bạn đang yếu dần.}
{&Nước nhỏ giọt.|Có thứ gì đó chuyển động.|Im lặng.}
~ temp found = RANDOM(1, 6)
~ gold += found
Bạn tìm thấy {found} đồng vàng {found > 4: trong một chiếc rương cũ|trên mặt đất}. {~May thật!|Không tệ.|Chà, chà.}
+ {cave < 5} [Tìm tiếp]
	-> cave
+ [Rời đi]
	Bạn rời đi với {gold} đồng vàng{gold > 15:, một gia tài nho nhỏ}.
	-> END
