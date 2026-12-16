// Tunnel (-> tên ->) quay lại nơi nó được gọi. Hàm
// trả về một giá trị.
VAR energy = 3

Bạn đi theo con đường mòn lên núi.
-> rest ->
Đường trở nên dốc hơn.
~ energy = lower(energy, 2)
-> rest ->
Bạn lên đến đỉnh với {energy} điểm năng lượng.
-> END

=== rest ===
{energy >= 3: Bạn chưa cần nghỉ. ->->}
Một tảng đá phẳng nằm dưới nắng.
* [Ngồi xuống]
	~ energy++
	Bạn thấy khỏe hơn.
* [Đi tiếp]
- ->->

=== function lower(value, by) ===
{ value > by:
	~ return value - by
}
~ return 0
