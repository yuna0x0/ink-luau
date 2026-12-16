// tunnel (-> name ->) กลับมายังจุดที่เรียก
// ฟังก์ชันคืนค่า
VAR energy = 3

คุณเดินตามทางขึ้นภูเขา
-> rest ->
ทางเริ่มชันขึ้น
~ energy = lower(energy, 2)
-> rest ->
คุณถึงยอดเขาโดยเหลือพลัง {energy} หน่วย
-> END

=== rest ===
{energy >= 3: คุณยังไม่ต้องพัก ->->}
มีหินแบนก้อนหนึ่งอยู่กลางแดด
* [นั่งลง]
	~ energy++
	รู้สึกดีขึ้นแล้ว
* [เดินต่อ]
- ->->

=== function lower(value, by) ===
{ value > by:
	~ return value - by
}
~ return 0
