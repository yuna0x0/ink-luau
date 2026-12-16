// LIST chứa các trạng thái, hoặc một tập hợp đồ vật
LIST kettle = cold, (warm), boiling
LIST things = cup, tea, sugar
VAR tray = ()

-> kitchen

=== kitchen ===
// Mỗi mục của danh sách có một đoạn văn bản riêng
Nước trong ấm {kettle == cold:còn lạnh}{kettle == warm:hơi nóng}{kettle == boiling:đang sôi}. <>
Trên khay: {tray:{tray ? cup:cốc{LIST_COUNT(tray) > 1:, }}{tray ? tea:trà{tray ? sugar:, }}{tray ? sugar:đường}|chưa có gì}.
+ {kettle < boiling} [Đun ấm nước]
	~ kettle++
	-> kitchen
+ {tray !? cup} [Lấy cốc]
	~ tray += cup
	-> kitchen
+ {tray !? tea} [Lấy trà]
	~ tray += tea
	-> kitchen
+ {tray !? sugar} [Lấy đường]
	~ tray += sugar
	-> kitchen
+ {kettle == boiling && tray ? (cup, tea)} [Pha trà]
	Bạn pha trà{tray ? sugar: với đường}.
	-> END
